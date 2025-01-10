import {model, property} from '@loopback/repository';

@model()
export class RegisterRequest {
  @property({
    type: 'string',
    require: true,
  })
  email: string;

  @property({
    type: 'string',
    require: true,
  })
  password: string;

  @property({
    type: 'date',
    required: true,
    jsonSchema: {
      format: 'date',
    },
  })
  dob: Date;
}
