import {inject} from '@loopback/core';
import {DefaultCrudRepository} from '@loopback/repository';
import {FriendsDbDataSource} from '../datasources';
import {Hobby, HobbyRelations} from '../models';

export class HobbyRepository extends DefaultCrudRepository<
  Hobby,
  typeof Hobby.prototype.id,
  HobbyRelations
> {
  constructor(
    @inject('datasources.friends_db') dataSource: FriendsDbDataSource,
  ) {
    super(Hobby, dataSource);
  }
}
