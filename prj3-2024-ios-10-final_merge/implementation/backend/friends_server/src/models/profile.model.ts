import {Entity, hasMany, model, property, belongsTo} from '@loopback/repository';
import {CharactersEnum} from '../dtos/profile/charactersEnum.enum';
import {Hobby} from './hobby.model';
import {ProfileHobby} from './profile-hobby.model';
import {Image} from './image.model';

@model()
export class Profile extends Entity {
  @property({
    type: 'number',
    required: true,
  })
  userId: number;

  @property({
    type: 'number',
    id: true,
    generated: true,
  })
  id: number;

  @property({
    type: 'string',
    required: true,
  })
  name: string;

  @property({
    type: 'string',
  })
  bio?: string;

  @property({
    type: 'string',
    jsonSchema: {
      enum: Object.values(CharactersEnum),
    },
  })
  character?: CharactersEnum;

  @hasMany(() => Hobby, {
    through: {
      model: () => ProfileHobby,
      keyFrom: 'profileId',
      keyTo: 'hobbyId',
    },
    name: 'hobbies',
  })
  hobbies: Hobby[];

  @belongsTo(() => Image)
  profilePicId: number;

  @belongsTo(() => Image)
  headerPicId: number;

  constructor(data?: Partial<Profile>) {
    super(data);
  }
}

export interface ProfileRelations {
  // describe navigational properties here
}

export type ProfileWithRelations = Profile & ProfileRelations;
