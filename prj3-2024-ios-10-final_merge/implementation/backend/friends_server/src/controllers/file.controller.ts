// Basic file controller logic, mainly used for testing
import {inject} from '@loopback/core';
import { get, HttpErrors, param, post, Request, requestBody, Response, RestBindings } from '@loopback/rest';

import fs from 'fs';
import path from 'path';
import multer from 'multer';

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
    cb(null, UPLOAD_PATH); // Where to save the file 
  },
  filename: function (req, file, cb) {
    cb(null, `${Date.now()}-${file.originalname}`); 
  },
});
const upload = multer({ storage });


export class FileController {
  constructor() {}

  @post('/files/upload', {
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
    @requestBody.file()
    request: Request,
    @inject(RestBindings.Http.RESPONSE) response: Response,
  ): Promise<object> {
    return new Promise<object>((resolve, reject) => {
      upload.any()(request, response, (err: any) => {
        if (err) {
          reject(err); 
          return;
        } 
  
        resolve(FileController.getFilesAndFields(request));
      })
    });
  }

  private static getFilesAndFields(request: Request) {
    const uploadedFiles = request.files;
    if (!uploadedFiles) {
      throw new HttpErrors.BadRequest('No files uploaded');
    }
  
    const mapper = (f: globalThis.Express.Multer.File) => ({
      fieldname: f.fieldname,
      originalname: f.originalname,
      encoding: f.encoding,
      mimetype: f.mimetype,
      size: f.size,
    });
    
    let files: object[] = [];
    if (Array.isArray(uploadedFiles)) {
      files = uploadedFiles.map(mapper);
    } else {
      for (const filename in uploadedFiles) {
        files.push(...uploadedFiles[filename].map(mapper));
      }
    }
    return {files, fields: request.body};
  }

  @get('/files/download/{filename}', {
    responses: {
      200: {
        description: 'File download',
      },
    },
  })
  async fileDownload(
    @param.path.string('filename') filename: string,
    @inject(RestBindings.Http.RESPONSE) response: Response,
  ) {
    const filePath = path.join(UPLOAD_PATH, filename);

    if (fs.existsSync(filePath)) {
      response.download(filePath);
    } else {
      response.status(404).send('File not found');
    }
  }
}