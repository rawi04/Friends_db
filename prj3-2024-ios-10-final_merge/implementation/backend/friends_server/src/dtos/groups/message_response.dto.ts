import {model, property} from '@loopback/repository';

@model()
export class MessageResponse {
  @property({
    type: 'number',
  })
  userId: number;

  @property({
    type: 'date',
  })
  postedAt: Date;

  @property({
    type: 'string',
  })
  message: string;
}
