import {Entity, model, property} from '@loopback/repository';

@model()
export class ProfileHobby extends Entity {
  @property({
    type: 'number',
    id: true,
    generated: true,
  })
  id: number;

  @property({
    type: 'number',
    required: true,
  })
  profileId: number;

  @property({
    type: 'number',
    required: true,
  })
  hobbyId: number;

  constructor(data?: Partial<ProfileHobby>) {
    super(data);
  }
}

export interface ProfileHobbyRelations {
  // describe navigational properties here
}

export type ProfileHobbyWithRelations = ProfileHobby & ProfileHobbyRelations;
