import {model, property} from '@loopback/repository';
import {CharactersEnum} from './charactersEnum.enum';

@model()
export class UpdateProfileRequest {
  @property({
    type: 'number',
    required: true,
  })
  userId: number;

  @property({
    type: 'string',
    required: true,
  })
  name: string;

  @property({
    type: 'string',
  })
  bio?: string;

  @property({
    type: 'string',
    jsonSchema: {
      enum: Object.values(CharactersEnum),
    },
  })
  character?: string;

  @property({
    type: 'array',
    itemType: 'number',
  })
  hobbiesIds: number[];
}
