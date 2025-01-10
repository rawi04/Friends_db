import {inject} from '@loopback/core';
import {repository} from '@loopback/repository';
import {
  get,
  getModelSchemaRef,
  HttpErrors,
  param,
  post,
  put,
  requestBody,
  response,
} from '@loopback/rest';
import {ProfileResponse} from '../dtos/groups/profile_response.dto';
import {CharactersEnum} from '../dtos/profile/charactersEnum.enum';
import {CreateProfileRequest} from '../dtos/profile/create_profile_request.dto';
import {UpdateProfileRequest} from '../dtos/profile/update_profile_request.dto';
import {ServiceError} from '../errors/service-error.error';
import {Profile} from '../models';
import {
  HobbyRepository,
  ProfileHobbyRepository,
  ProfileRepository,
} from '../repositories';
import {DtoMapper} from '../services/dto-mapper.service';
import {JwtService} from '../services/jwt.service';

export class ProfileController {
  constructor(
    @repository(ProfileRepository)
    public profileRepository: ProfileRepository,
    @repository(HobbyRepository)
    public hobbyRepository: HobbyRepository,
    @repository(ProfileHobbyRepository)
    public profileHobbyRepository: ProfileHobbyRepository,
    @inject('services.JWT') private jwt: JwtService,
    @inject('services.DtoMapper') private dtoMapper: DtoMapper,
  ) {}

  @post('/profiles')
  @response(200, {
    description: 'Profile model instance',
    content: {'application/json': {schema: getModelSchemaRef(Profile)}},
  })
  async create(
    @requestBody({
      content: {
        'application/json': {
          schema: getModelSchemaRef(CreateProfileRequest),
        },
      },
    })
    profile: CreateProfileRequest,
    @param.header.string('Authorization') token: string,
  ): Promise<ProfileResponse> {
    // await this.jwt.verifyToken(token, profile.userId);
    const {hobbiesIds, ...profileProps} = profile;
    const found = await this.profileRepository.findOne({
      where: {userId: profileProps.userId},
    });
    if (found) {
      ServiceError.PROFILE_ALREADY_EXISTS.throwHttp();
    }
    const createdProfile = await this.profileRepository.create({
      userId: profileProps.userId,
      name: profileProps.name,
      bio: profileProps.bio,
      character: profileProps.character as CharactersEnum,
    });
    await this.profileRepository.linkHobbiesToUser(
      hobbiesIds,
      createdProfile.id,
    );
    const profileToReturn = await this.profileRepository.findById(
      createdProfile.id,
      {
        include: ['hobbies'],
      },
    );
    return this.dtoMapper.mapProfile(profileToReturn);
  }

  @get('/profiles/{userId}')
  @response(200, {
    description: 'Profile model instance',
    content: {
      'application/json': {
        schema: getModelSchemaRef(Profile, {includeRelations: true}),
      },
    },
  })
  async findByUserId(
    @param.path.number('userId') userId: number,
    @param.header.string('Authorization') token: string,
  ): Promise<ProfileResponse> {
    // await this.jwt.verifyToken(token);
    try {
      const profile = await this.profileRepository.getProfileByUserId(userId);
      return this.dtoMapper.mapProfile(profile);
    } catch (error) {
      if (error instanceof ServiceError) {
        console.log('catching Service error');
        error.throwHttp();
      }
      throw new HttpErrors.InternalServerError('Something went wrong');
    }
  }

  @put('/profiles/{userId}')
  @response(204, {
    description: 'Profile updated succesfully',
  })
  async replaceById(
    @param.path.number('userId') userId: number,
    @requestBody() profile: UpdateProfileRequest,
    @param.header.string('Authorization') token: string,
  ): Promise<ProfileResponse> {
    // await this.jwt.verifyToken(token, profile.userId);
    try {
      const foundProfile = await this.profileRepository.getProfileByUserId(
        profile.userId,
      );
      await this.profileRepository.updateById(foundProfile.id, {
        name: profile.name,
        bio: profile.bio,
        character: profile.character as CharactersEnum,
      });
      await this.profileHobbyRepository.deleteAll({
        profileId: foundProfile.id,
      });
      await this.profileRepository.linkHobbiesToUser(
        profile.hobbiesIds,
        foundProfile.id,
      );
      const profileResponse = await this.profileRepository.findById(
        foundProfile.id,
        {
          include: ['hobbies'],
        },
      );
      return this.dtoMapper.mapProfile(profileResponse);
    } catch (error) {
      if (error instanceof ServiceError) {
        error.throwHttp();
      }
      throw new HttpErrors.InternalServerError('Something went wrong');
    }
  }
}
