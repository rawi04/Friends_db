import {model, property} from '@loopback/repository';
import {CharactersEnum} from '../profile/charactersEnum.enum';

@model()
export class ProfileResponse {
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
  character?: string | null;

  @property({
    type: 'array',
    itemType: 'number',
  })
  hobbiesIds: number[];
}
