import {inject} from '@loopback/core';
import {repository} from '@loopback/repository';
import {
  getModelSchemaRef,
  HttpErrors,
  post,
  requestBody,
  response,
} from '@loopback/rest';
import {Hasher, Validator} from '../services';

import {LoginRequest} from '../dtos/login/login_request.dto';
import {LoginResponse} from '../dtos/login/login_response.dto';
import {ServiceError} from '../errors/service-error.error';
import {FriendsUser} from '../models';
import {FriendsUserRepository, HobbyRepository} from '../repositories';
import {DtoMapper} from '../services/dto-mapper.service';
import {JwtService} from '../services/jwt.service';

export class LoginController {
  constructor(
    @repository(FriendsUserRepository)
    public friendsUserRepository: FriendsUserRepository,
    @repository(HobbyRepository)
    public hobbyRepository: HobbyRepository,
    @inject('services.Validator') private validator: Validator,
    @inject('services.Hasher') private hasher: Hasher,
    @inject('services.JWT') private jwt: JwtService,
    @inject('services.DtoMapper') private dtoMapper: DtoMapper,
  ) {}

  @post('/login')
  @response(200, {
    description: 'FriendsUser instance',
    content: {'application/json': {schema: getModelSchemaRef(FriendsUser)}},
  })
  public async login(
    @requestBody({
      content: {
        'application/json': {
          schema: {'x-ts-type': LoginRequest},
        },
      },
    })
    loginRequest: LoginRequest,
  ): Promise<LoginResponse> {
    try {
      this.validator.validateLogin(loginRequest);
      const user = await this.friendsUserRepository.getUserByEmail(
        loginRequest.email,
      );
      await this.hasher.checkPassword(loginRequest.password, user.password);
      const token = await this.jwt.generateToken(user);
      const userProfile = await this.friendsUserRepository.getProfileByUserId(
        user.id,
      );
      const groupsOfUser = await this.friendsUserRepository.getGroupsOfUser(
        user.id,
      );
      const allHobbies = await this.hobbyRepository.find();
      return {
        userId: user.id,
        token: token,
        userProfile: userProfile
          ? this.dtoMapper.mapProfile(userProfile)
          : null,
        groupsOfUser: groupsOfUser.map(group => this.dtoMapper.mapGroup(group)),
        allHobbies: allHobbies,
      };
    } catch (error) {
      if (error instanceof ServiceError) {
        error.throwHttp();
      }
      throw new HttpErrors.InternalServerError('Something went wrong');
    }
  }
}
