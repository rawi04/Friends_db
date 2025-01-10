import { Request, HttpErrors } from "@loopback/rest";
import { FileNameService } from "./filename.service";
import { inject } from "@loopback/core";
import { Image } from "../../models";
import { repository } from "@loopback/repository";
import { ImageRepository } from "../../repositories";

export class ImageHandler {
  constructor(
    @inject('services.images.FileNameService') private filenameService: FileNameService,
    @repository(ImageRepository) private imageRepository: ImageRepository,
  ){}

  private mapToModel(f: globalThis.Express.Multer.File, userId: number): Image {
    const sanitizedFilename = this.filenameService.sanitizeFilename(f.originalname);
  
    return new Image({
      userId: userId,
      path: f.path,
      originalName: sanitizedFilename,
      fileName: f.filename,
      mimeType: f.mimetype,
      size: f.size,
    });
  }

  getFilesAndFields(request: Request, userId: number): { images: Image[] } {
    const uploadedFiles = request.files;

    if (!uploadedFiles) {
      throw new HttpErrors.BadRequest('No files uploaded');
    }

    let images: Image[] = [];
    if (Array.isArray(uploadedFiles)) {
      for (const file of uploadedFiles){
        const image = this.mapToModel(file, userId);
        images.push(image)
      }
    } else { 
      // uploadedFiles may be an object (an array of arrays of files), so handling accordingly
      for (const fieldName in uploadedFiles) {
        for (const file of uploadedFiles[fieldName]) {
          const image = this.mapToModel(file, userId);
          images.push(image);
        }
      }
    }
    return { images };
  }
    
   
}