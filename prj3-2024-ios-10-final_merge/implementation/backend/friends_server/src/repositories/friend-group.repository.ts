import {inject} from '@loopback/core';
import {DefaultCrudRepository} from '@loopback/repository';
import {FriendsDbDataSource} from '../datasources';
import {FriendGroup} from '../models';

export class FriendGroupRepository extends DefaultCrudRepository<
  FriendGroup,
  typeof FriendGroup.prototype.id
> {
  constructor(
    @inject('datasources.friends_db') dataSource: FriendsDbDataSource,
  ) {
    super(FriendGroup, dataSource);
  }
}
