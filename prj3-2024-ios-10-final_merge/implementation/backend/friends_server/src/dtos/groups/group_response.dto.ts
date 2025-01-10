import {model, property} from '@loopback/repository';
import {Coordinates} from '../global/coordinates.model';
import {MemberResponse} from './member_response.dto';

@model()
export class GroupResponse {
  @property({
    type: 'number',
  })
  id: number;

  @property({
    type: 'string',
  })
  name: string;

  @property({
    type: 'object',
    objectType: Coordinates,
  })
  coordinates: Coordinates;

  @property({
    type: 'date',
  })
  createdAt: Date;

  @property({
    type: 'array',
    itemType: MemberResponse,
  })
  members: MemberResponse[];
}
