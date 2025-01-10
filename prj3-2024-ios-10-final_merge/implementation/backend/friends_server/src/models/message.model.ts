import {belongsTo, Entity, model, property} from '@loopback/repository';
import {Group} from './group.model';

@model()
export class Message extends Entity {
  @property({
    type: 'number',
    id: true,
    generated: true,
  })
  id: number;

  @property({
    type: 'number',
    reqired: true,
  })
  userId: number;

  @property({
    type: 'date',
    required: true,
  })
  postedAt: Date;

  @property({
    type: 'string',
  })
  message: string;

  @belongsTo(() => Group)
  groupId: number;

  constructor(data?: Partial<Message>) {
    super(data);
  }
}

export interface MessageRelations {
  // descrive navigational properties here
}

export type MessageWithRelations = Message & MessageRelations;
