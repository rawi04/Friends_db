import {inject} from '@loopback/core';
import {DefaultCrudRepository} from '@loopback/repository';
import {FriendsDbDataSource} from '../datasources';
import {Message, MessageRelations} from '../models';

export class MessageRepository extends DefaultCrudRepository<
  Message,
  typeof Message.prototype.id,
  MessageRelations
> {
  constructor(
    @inject('datasources.friends_db') dataSource: FriendsDbDataSource,
  ) {
    super(Message, dataSource);
  }
}
