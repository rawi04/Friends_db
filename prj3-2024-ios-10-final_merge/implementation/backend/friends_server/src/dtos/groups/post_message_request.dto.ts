import {model, property} from '@loopback/repository';

@model()
export class PostMessageRequest {
  @property({
    type: 'number',
    required: true,
  })
  userId: number;

  @property({
    type: 'string',
  })
  message: string;
}
