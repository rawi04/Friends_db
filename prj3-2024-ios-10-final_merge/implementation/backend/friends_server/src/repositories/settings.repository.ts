import {inject} from '@loopback/core';
import {DefaultCrudRepository} from '@loopback/repository';
import {FriendsDbDataSource} from '../datasources';
import {Settings, SettingsRelations} from '../models';

export class SettingsRepository extends DefaultCrudRepository<
  Settings,
  typeof Settings.prototype.id,
  SettingsRelations
> {
  constructor(
    @inject('datasources.friends_db') dataSource: FriendsDbDataSource,
  ) {
    super(Settings, dataSource);
  }
}
