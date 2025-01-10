import {Entity, model, property} from '@loopback/repository';

@model()
export class Settings extends Entity {
  @property({
    type: 'number',
    id: true,
    generated: true,
  })
  id: number;

  @property({
    type: 'number',
  })
  friendsUserId: number;

   // idk if this should be a bool but leaving it to fill the model
   @property({
    type: 'boolean',
  })
  canChangePassword: boolean;

  constructor(data?: Partial<Settings>) {
    super(data);
  }
}

export interface SettingsRelations {
  // describe navigational properties here
}

export type SettingsWithRelations = Settings & SettingsRelations;
