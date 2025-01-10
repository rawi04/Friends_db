import {model, property} from '@loopback/repository';

@model()
export class GetProfileResponse {
  // @property({
  //   type: 'number',
  // })
  // userId: number;

  // @property({
  //   type: 'number',
  // })
  // profileId: number;

  @property({
    type: 'string',
  })
  name: string;

  @property({
    type: 'string',
  })
  bio?: string;

  @property({
    type: 'string',
  })
  character?: string;

  @property({
    type: 'array',
    itemType: 'number',
  })
  hobbiesIds: number[];
}
