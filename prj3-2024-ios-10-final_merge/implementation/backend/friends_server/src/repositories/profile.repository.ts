import {Getter, inject} from '@loopback/core';
import {
  BelongsToAccessor,
  DefaultCrudRepository,
  HasManyThroughRepositoryFactory,
  repository,
} from '@loopback/repository';
import {FriendsDbDataSource} from '../datasources';
import {ServiceError} from '../errors/service-error.error';
import {
  FriendsUser,
  Hobby,
  Image,
  Profile,
  ProfileHobby,
  ProfileRelations,
} from '../models';
import {FriendsUserRepository} from './friends-user.repository';
import {HobbyRepository} from './hobby.repository';
import {ImageRepository} from './image.repository';
import {ProfileHobbyRepository} from './profile-hobby.repository';

export class ProfileRepository extends DefaultCrudRepository<
  Profile,
  typeof Profile.prototype.id,
  ProfileRelations
> {
  public readonly user: BelongsToAccessor<
    FriendsUser,
    typeof Profile.prototype.id
  >;
  public readonly hobbies: HasManyThroughRepositoryFactory<
    Hobby,
    typeof Hobby.prototype.id,
    ProfileHobby,
    typeof ProfileHobby.prototype.id
  >;

  public readonly profilePic: BelongsToAccessor<
    Image,
    typeof Profile.prototype.id
  >;

  public readonly headerPic: BelongsToAccessor<
    Image,
    typeof Profile.prototype.id
  >;

  constructor(
    @inject('datasources.friends_db') dataSource: FriendsDbDataSource,
    @repository.getter('UserRepository')
    protected userRepositoryGetter: Getter<FriendsUserRepository>,
    @repository.getter('HobbyRepository')
    protected hobbyRepositoryGetter: Getter<HobbyRepository>,
    @repository.getter('ProfileHobbyRepository')
    protected profileHobbyRepositoryGetter: Getter<ProfileHobbyRepository>,
    @repository.getter('ImageRepository')
    protected imageRepositoryGetter: Getter<ImageRepository>,
    @repository(HobbyRepository)
    protected hobbyRepository: HobbyRepository,
  ) {
    super(Profile, dataSource);
    this.headerPic = this.createBelongsToAccessorFor(
      'headerPic',
      imageRepositoryGetter,
    );
    this.registerInclusionResolver(
      'headerPic',
      this.headerPic.inclusionResolver,
    );
    this.profilePic = this.createBelongsToAccessorFor(
      'profilePic',
      imageRepositoryGetter,
    );
    this.registerInclusionResolver(
      'profilePic',
      this.profilePic.inclusionResolver,
    );
    this.hobbies = this.createHasManyThroughRepositoryFactoryFor(
      'hobbies',
      hobbyRepositoryGetter,
      profileHobbyRepositoryGetter,
    );
    this.registerInclusionResolver('hobbies', this.hobbies.inclusionResolver);
  }

  async getProfileByUserId(userId: number): Promise<Profile> {
    const found = await this.findOne({
      where: {
        userId: userId,
      },
      include: ['hobbies'],
    });
    if (!found) {
      console.log('throwing service error profile not found');
      throw ServiceError.PROFILE_NOT_FOUND;
    }
    return found;
  }

  async linkHobbiesToUser(hobbiesIds: number[], userId: number) {
    if (hobbiesIds && hobbiesIds.length > 0) {
      for (const hobbyId of hobbiesIds) {
        const hobby = await this.hobbyRepository.findById(hobbyId);
        if (!hobby) {
          throw ServiceError.HOBBY_NOT_FOUND;
        }
        await this.hobbies(userId).link(hobbyId);
      }
    }
  }
}
