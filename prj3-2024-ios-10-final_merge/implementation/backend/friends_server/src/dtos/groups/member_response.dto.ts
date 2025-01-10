import {model, property} from '@loopback/repository';
import {ProfileResponse} from './profile_response.dto';

@model()
export class MemberResponse {
  @property({
    type: 'number',
    required: true,
  })
  id: number;

  @property({
    type: 'date',
  })
  dob: Date;

  @property({
    type: 'object',
    objectType: ProfileResponse,
  })
  profile: ProfileResponse;
}
