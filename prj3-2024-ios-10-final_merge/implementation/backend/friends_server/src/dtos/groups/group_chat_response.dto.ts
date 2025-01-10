import {model, property} from '@loopback/repository';
import {MessageResponse} from './message_response.dto';

@model()
export class GroupChatResponse {
  @property({
    type: 'number',
  })
  groupId: number;

  @property({
    type: 'array',
    itemType: MessageResponse,
  })
  messages: MessageResponse[];
}
