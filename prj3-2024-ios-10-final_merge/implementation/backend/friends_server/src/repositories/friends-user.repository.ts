import {Getter, inject} from '@loopback/core';
import {
  DefaultCrudRepository,
  HasManyThroughRepositoryFactory,
  HasOneRepositoryFactory,
  repository, HasManyRepositoryFactory} from '@loopback/repository';
import {FriendsDbDataSource} from '../datasources';
import {RegisterRequest} from '../dtos/register/register_request.dto';
import {ServiceError} from '../errors/service-error.error';
import {
  FriendGroup,
  FriendsUser,
  FriendsUserRelations,
  Group,
  GroupWithRelations,
  Profile,
  Settings, Image} from '../models';
import {FriendGroupRepository} from './friend-group.repository';
import {GroupRepository} from './group.repository';
import {ProfileRepository} from './profile.repository';
import {SettingsRepository} from './settings.repository';
import {ImageRepository} from './image.repository';

export class FriendsUserRepository extends DefaultCrudRepository<
  FriendsUser,
  typeof FriendsUser.prototype.id,
  FriendsUserRelations
> {
  public readonly profile: HasOneRepositoryFactory<
    Profile,
    typeof FriendsUser.prototype.id
  >;

  public readonly settings: HasOneRepositoryFactory<
    Settings,
    typeof FriendsUser.prototype.id
  >;

  public readonly groups: HasManyThroughRepositoryFactory<
    Group,
    typeof Group.prototype.id,
    FriendGroup,
    typeof FriendGroup.prototype.id
  >;

  public readonly profilePic: HasManyRepositoryFactory<Image, typeof FriendsUser.prototype.id>;

  public readonly headerPic: HasManyRepositoryFactory<Image, typeof FriendsUser.prototype.id>;

  constructor(
    @inject('datasources.friends_db') dataSource: FriendsDbDataSource,
    @repository.getter('ProfileRepository')
    protected profileRepositoryGetter: Getter<ProfileRepository>,
    @repository.getter('SettingsRepository')
    protected settingsRepositoryGetter: Getter<SettingsRepository>,
    @repository.getter('GroupRepository')
    protected groupRepositoryGetter: Getter<GroupRepository>,
    @repository.getter('FriendGroupRepository')
    protected friendGroupRepositoryGetter: Getter<FriendGroupRepository>, @repository.getter('ImageRepository') protected imageRepositoryGetter: Getter<ImageRepository>,
  ) {
    super(FriendsUser, dataSource);
    this.headerPic = this.createHasManyRepositoryFactoryFor('headerPic', imageRepositoryGetter,);
    this.registerInclusionResolver('headerPic', this.headerPic.inclusionResolver);
    this.profilePic = this.createHasManyRepositoryFactoryFor('profilePic', imageRepositoryGetter,);
    this.registerInclusionResolver('profilePic', this.profilePic.inclusionResolver);
    this.profile = this.createHasOneRepositoryFactoryFor(
      'profile',
      profileRepositoryGetter,
    );
    this.registerInclusionResolver('profile', this.profile.inclusionResolver);
    this.settings = this.createHasOneRepositoryFactoryFor(
      'settings',
      settingsRepositoryGetter,
    );
    this.registerInclusionResolver('settings', this.settings.inclusionResolver);
    this.groups = this.createHasManyThroughRepositoryFactoryFor(
      'groups',
      groupRepositoryGetter,
      friendGroupRepositoryGetter,
    );
    this.registerInclusionResolver('groups', this.groups.inclusionResolver);
  }

  async getUserById(userId: number): Promise<FriendsUser> {
    const user = await this.findById(userId, {
      include: ['profile'],
    });
    if (!user) {
      throw ServiceError.USER_NOT_FOUND;
    }
    return user;
  }
  //ASK ABOUT THIS = is this fine to make such simple func and throw custom error? Its not strictly related to repo, because it checks if email in use -> its more controller thing
  async registerNewUser(registerRequest: RegisterRequest) {
    try {
      return await this.create({
        email: registerRequest.email,
        password: registerRequest.password,
        dob: registerRequest.dob,
      });
    } catch (error) {
      if (error.code === '23505') {
        throw ServiceError.EMAIL_IN_USE;
      }
      throw error;
    }
  }

  async getUserByEmail(email: string): Promise<FriendsUser> {
    const user = await this.findOne({
      where: {
        email: email,
      },
    });
    if (!user) {
      throw ServiceError.USER_NOT_FOUND;
    }
    return user;
  }

  async canSearchForGroups(userId: number) {
    const profile = await this.getProfileByUserId(userId);
    if (!profile?.character) {
      throw ServiceError.CANNOT_SEARCH_FOR_GROUP;
    }
  }

  async getProfileByUserId(userId: number): Promise<Profile | null> {
    let userProfile;
    try {
      userProfile = await this.profile(userId).get({
        include: ['hobbies'],
      });
    } catch (error) {
      // if (error.code !== 'ENTITY_NOT_FOUND') {
      //   throw ServiceError.WOOPSIE;
      // }
      userProfile = null;
    }
    return userProfile;
  }

  async getGroupsOfUser(userId: number): Promise<GroupWithRelations[]> {
    return this.groups(userId).find({
      include: [
        {
          relation: 'members',
          scope: {
            include: [
              {
                relation: 'profile',
                scope: {
                  include: ['hobbies'],
                },
              },
            ],
          },
        },
      ],
    });
  }
}
