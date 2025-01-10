import {model, property} from '@loopback/repository';

@model()
export class Coordinates {
  @property({
    type: 'number',
    required: true,
  })
  latitude: number;

  @property({
    type: 'number',
    required: true,
  })
  longitude: number;
}
