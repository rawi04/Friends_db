import {belongsTo, Entity, model, property} from '@loopback/repository';
import { FriendsUser } from './friends-user.model';

@model()
export class Image extends Entity {
  @property({
    type: 'number',
    id: true,
    generated: true,
  })
  id?: number;

  @belongsTo(() => FriendsUser)
  userId: number;

  @property({
    type: 'string',
    required: true,
  })
  path: string;

  @property({
    type: 'string',
    required: true,
  })
  originalName: string; // Name of the file on the uploader's computer

  @property({
    type: 'string',
    required: true,
  })
  fileName: string;  // Name assigned by multer

  @property({
    type: 'string',
    required: true, 
  })
  mimeType: string; // Value of the `Content-Type` header (jpg, png, etc)

  @property({
    type: 'number',
    required: true,   
  })
  size: number;  // In bytes

  constructor(data?: Partial<Image>) {
    super(data);
  }

}

export interface ImageRelations {
  // describe navigational properties here
}

export type ImageWithRelations = Image & ImageRelations;
