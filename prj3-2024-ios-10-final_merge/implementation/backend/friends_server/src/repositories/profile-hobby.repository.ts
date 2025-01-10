import {inject} from '@loopback/core';
import {DefaultCrudRepository} from '@loopback/repository';
import {FriendsDbDataSource} from '../datasources';
import {ProfileHobby, ProfileHobbyRelations} from '../models';

export class ProfileHobbyRepository extends DefaultCrudRepository<
  ProfileHobby,
  typeof ProfileHobby.prototype.id,
  ProfileHobbyRelations
> {
  constructor(
    @inject('datasources.friends_db') dataSource: FriendsDbDataSource,
  ) {
    super(ProfileHobby, dataSource);
  }
}
