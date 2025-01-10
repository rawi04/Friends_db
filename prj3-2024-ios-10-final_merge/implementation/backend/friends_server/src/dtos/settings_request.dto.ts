import {model, property} from '@loopback/repository';

@model()
export class SettingsRequest {
  @property({
    type: 'number',
    required: true,
  })
  userId: number;


  // idk if this should be a bool but leaving it to fill the settings model
  @property({
    type: 'boolean',
  })
  canChangePassword: boolean;
}
