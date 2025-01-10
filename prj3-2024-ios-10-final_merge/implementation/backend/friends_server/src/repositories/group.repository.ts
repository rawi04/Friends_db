import {Getter, inject} from '@loopback/core';
import {
  DefaultCrudRepository,
  HasManyRepositoryFactory,
  HasManyThroughRepositoryFactory,
  repository,
} from '@loopback/repository';
import {FriendsDbDataSource} from '../datasources';
import {FriendsUser, Group, GroupRelations, Message} from '../models';
import {FriendGroup} from '../models/friend-group.model';
import {FriendGroupRepository} from './friend-group.repository';
import {FriendsUserRepository} from './friends-user.repository';
import {MessageRepository} from './message.repository';

export class GroupRepository extends DefaultCrudRepository<
  Group,
  typeof Group.prototype.id,
  GroupRelations
> {
  public readonly members: HasManyThroughRepositoryFactory<
    FriendsUser,
    typeof FriendsUser.prototype.id,
    FriendGroup,
    typeof FriendGroup.prototype.id
  >;
  public readonly chat: HasManyRepositoryFactory<
    Message,
    typeof Message.prototype.id
  >;

  constructor(
    @inject('datasources.friends_db') dataSource: FriendsDbDataSource,
    @repository.getter('FriendsUserRepository')
    protected userRepositoryGetter: Getter<FriendsUserRepository>,
    @repository.getter('FriendGroupRepository')
    protected friendGroupRepositoryGetter: Getter<FriendGroupRepository>,
    @repository.getter('MessageRepository')
    protected chatRepositoryGetter: Getter<MessageRepository>,
  ) {
    super(Group, dataSource);
    this.members = this.createHasManyThroughRepositoryFactoryFor(
      'members',
      userRepositoryGetter,
      friendGroupRepositoryGetter,
    );
    this.registerInclusionResolver('members', this.members.inclusionResolver);
    this.chat = this.createHasManyRepositoryFactoryFor(
      'chat',
      chatRepositoryGetter,
    );
    this.registerInclusionResolver('chat', this.chat.inclusionResolver);
  }
}
