import {Entity, model, property} from '@loopback/repository';

@model()
export class Hobby extends Entity {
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
  Description: string;

  constructor(data?: Partial<Hobby>) {
    super(data);
  }
}

export interface HobbyRelations {
  // describe navigational properties here
}

export type HobbyWithRelations = Hobby & HobbyRelations;
