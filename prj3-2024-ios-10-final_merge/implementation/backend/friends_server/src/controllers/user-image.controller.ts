import {Count, CountSchema, Filter, repository, Where} from '@loopback/repository';
import {del, get, getModelSchemaRef, getWhereSchemaFor, HttpErrors, param, patch, post, Request, requestBody, response, Response, RestBindings} from '@loopback/rest';
import {FriendsUser,Image, Message,} from '../models';
import {FriendsUserRepository, ImageRepository} from '../repositories';

import fs from 'fs';
import path from 'path';
import multer from 'multer';
import * as stream from 'stream';
import { inject } from '@loopback/core';
import { FileController } from './file.controller';
import { ImageHandler } from '../services/images/image-handler.service';
import { FileNameService } from '../services/images/filename.service';


const UPLOAD_PATH = path.resolve(__dirname, '../../files');
async function createDirectory() {
  try {
    await fs.promises.mkdir(UPLOAD_PATH, { recursive: true });
    console.log('Directory created successfully!');
  } catch (err) {
    console.error('Error creating directory:', err);
  }
}
createDirectory();

const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, UPLOAD_PATH); 
  },
  filename: function (req, file, cb) {
    cb(null, `${Date.now()}-${file.originalname}`); 
  },
});
const upload = multer({ storage });


export class FriendsUserImageController {
  constructor(
    @repository(FriendsUserRepository) protected friendsUserRepository: FriendsUserRepository,
    @repository(ImageRepository) private imageRepository: ImageRepository,
    @inject('services.images.ImageHandler') private imageHandler: ImageHandler,
  ) { }

  @get('/users/{userId}/images/{imageId}/download', {
    responses: {
      200: {
        description: 'Image file download',
        content: {
          'application/octet-stream': {
            schema: {
              type: 'string',
              format: 'binary',
            },
          },
        },
      },
      404: {
        description: 'Image not found',
      },
    },
  })
  async imageDownload(
    @param.path.number('userId') userId: number,
    @param.path.number('imageId') imageId: number,
    @inject(RestBindings.Http.RESPONSE) response: Response,
    //add jwt
  ): Promise<void> {
    try {
      const image = await this.imageRepository.findOne({
        where: {
          id: imageId,
          userId: userId,
        },
      });
  
      if (!image) {
        throw new HttpErrors.NotFound('Image not found');
      }
  
      const filePath = path.join(UPLOAD_PATH, image.fileName);
      console.log('Serving file from:', filePath);
  
      if (!fs.existsSync(filePath)) {
        throw new HttpErrors.NotFound('File not found on server');
      }

      /*
      Doesnt work - connection aborted
      response.download(filePath, 'filename.ext', (err) => {
        if (err) {
          console.error(err);
          response.status(500).send("Error downloading file");
        }
      });
      */

      /*
      Doesnt work - 204 response
      return response.sendFile(filePath);
      */

      
    }catch (error){
      throw new HttpErrors.InternalServerError(`Error downloading file: , ${error.message}`);
    }
  }

  @get('/users/{userId}/images')
  @response(200, {
    description: 'Array of Image instances',
    content: {
      'application/json': {
        schema: {
          type: 'array',
          items: getModelSchemaRef(Image, {includeRelations: true}),
        },
      },
    },
  })
  async findImagesByUserId(
    @param.path.number('userId') userId: number,
    //add jwt
  ): Promise<Image[]> {
    try {
      const images = await this.imageRepository.find({where: {userId: userId}});
      return images;
    } catch (error) {
      console.error('Error fetching images:', error);
      throw error;
    }
  }

  @get('/users/{userId}/images/count')
  @response(200, {
    description: 'Image model count',
    content: {'application/json': {schema: CountSchema}},
  })
  async count(@param.where(Image) where?: Where<Image>): Promise<Count> {
    return this.imageRepository.count(where);
  }
  
  // Method to upload new files to the User's profile
  // The reason why the request isn't mapped to a dto is because multer (file handler) requires multipart/form-data
  // Works for both profile and header images
  @post('/users/{userId}/images/upload', {
    responses: {
      200: {
        content: {
          'application/json': {
            schema: {
              type: 'object',
            },
          },
        },
        description: 'Files and fields',
      },
    },
  })
  async fileUpload(
    @param.path.number('userId') userId: number, 
    @requestBody.file() request: Request,
    @inject(RestBindings.Http.RESPONSE) response: Response,
    //add jwt
  ): Promise<string> {
    const uploadsFolder = path.join(__dirname, '../../FILES', `${userId}`);

    return new Promise<string>((resolve, reject) => {
      if (!fs.existsSync(uploadsFolder)) {
        fs.mkdirSync(uploadsFolder, {recursive: true});
      }

      upload.any()(request, response, async (err: any) => {
        if (err) {
          reject(new HttpErrors.BadRequest(`Error uploading file: ${err.message}`));
          return;
        }

        try {
          const {images} = this.imageHandler.getFilesAndFields(request, userId);

          if (!images || images.length === 0) {
            reject(new HttpErrors.BadRequest('No valid images provided.'));
            return;
          }

          const savedImages = await Promise.all(
            images.map(async (image) => {
              const targetPath = path.join(uploadsFolder, image.fileName);
              fs.renameSync(image.path, targetPath); // Move file to the correct folder
              image.path = targetPath;

              await this.imageRepository.create(image);
              return image.fileName;
            }),
          );

          resolve(`Successfully uploaded ${savedImages.length} files.`);
        } catch (error) {
          reject(
            new HttpErrors.InternalServerError(
              `Failed to process uploaded files: ${error.message}`,
            ),
          );
        }
      });
    });
  }

  @del('/users/{userId}/images/{imageId}/delete', {
    responses: {
      '204': {
        description: 'Image delete success',
      },
    },
  })
  async delete(
    @param.path.number('imageId') imageId: number,
    //add jwt
  ){
    return this.imageRepository.deleteById(imageId);
  }
}
