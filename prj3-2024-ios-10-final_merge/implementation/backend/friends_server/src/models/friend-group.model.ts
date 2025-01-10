import {Entity, model, property} from '@loopback/repository';

@model()
export class FriendGroup extends Entity {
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
  userId: number;

  @property({
    type: 'number',
    required: true,
  })
  groupId: number;

  constructor(data?: Partial<FriendGroup>) {
    super(data);
  }
}

export interface FriendGroupRelations {
  // describe navigational properties here
}

export type FriendGroupWithRelations = FriendGroup & FriendGroupRelations;
