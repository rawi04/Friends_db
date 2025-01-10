import {model, property} from '@loopback/repository';
import {Hobby} from '../../models';
import {GroupResponse} from '../groups/group_response.dto';
import {ProfileResponse} from '../groups/profile_response.dto';

@model()
export class LoginResponse {
  @property({
    type: 'number',
    require: true,
  })
  userId: number;

  @property({
    type: 'string',
    require: true,
  })
  token: string;

  @property({
    type: 'object',
    objectType: ProfileResponse,
  })
  userProfile?: ProfileResponse | null;

  @property({
    type: 'array',
    itemType: GroupResponse,
  })
  groupsOfUser: GroupResponse[];

  @property({
    type: 'array',
    itemType: Hobby,
  })
  allHobbies: Hobby[];
}
