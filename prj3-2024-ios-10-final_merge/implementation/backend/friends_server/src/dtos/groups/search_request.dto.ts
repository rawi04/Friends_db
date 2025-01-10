import {model, property} from '@loopback/repository';
import {Coordinates} from '../global/coordinates.model';

@model()
export class SearchRequest {
  @property({
    type: 'number',
    required: true,
  })
  userId: number;

  @property({
    type: 'object',
    required: true,
    itemType: Coordinates,
  })
  coordinates: Coordinates;
}
