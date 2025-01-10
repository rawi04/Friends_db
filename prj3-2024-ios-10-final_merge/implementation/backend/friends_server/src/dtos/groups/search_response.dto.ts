import {model, property} from '@loopback/repository';
import {GroupResponse} from './group_response.dto';

model();
export class SearchResponse {
  @property({
    type: 'array',
    itemType: GroupResponse,
  })
  groupsOfUser: GroupResponse[];
}
