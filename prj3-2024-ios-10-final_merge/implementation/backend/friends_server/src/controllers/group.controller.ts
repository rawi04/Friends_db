import {inject} from '@loopback/core';
import {repository} from '@loopback/repository';
import {
  del,
  get,
  getModelSchemaRef,
  HttpErrors,
  param,
  post,
  requestBody,
  response,
} from '@loopback/rest';
import {Coordinates} from '../dtos/global/coordinates.model';
import {GroupChatResponse} from '../dtos/groups/group_chat_response.dto';
import {PostMessageRequest} from '../dtos/groups/post_message_request.dto';
import {SearchRequest} from '../dtos/groups/search_request.dto';
import {SearchResponse} from '../dtos/groups/search_response.dto';
import {ServiceError} from '../errors/service-error.error';
import {
  FriendsUserWithRelations,
  Group,
  GroupWithRelations,
  Message,
} from '../models';
import {
  FriendGroupRepository,
  FriendsUserRepository,
  GroupRepository,
  MessageRepository,
} from '../repositories';
import {CoordinatesHelper} from '../services/coordinates-helper.service';
import {DtoMapper} from '../services/dto-mapper.service';
import {GroupSearchingService} from '../services/group-searching.service';
import {JwtService} from '../services/jwt.service';

export class GroupController {
  constructor(
    @repository(GroupRepository)
    public groupRepository: GroupRepository,
    @repository(FriendsUserRepository)
    public userRepository: FriendsUserRepository,
    @repository(FriendGroupRepository)
    public friendGroupRepository: FriendGroupRepository,
    @repository(MessageRepository)
    public messageRepository: MessageRepository,
    @inject('services.JWT') private jwt: JwtService,
    @inject('services.CoordinatesHelper')
    private cordsHelper: CoordinatesHelper,
    @inject('services.GroupSearchingService')
    private searchingService: GroupSearchingService,
    @inject('services.DtoMapper')
    private dtoMapper: DtoMapper,
  ) {}

  @get('/groups/{userId}')
  @response(200, {
    description: 'Profile model instance',
    content: {
      'application/json': {
        schema: getModelSchemaRef(Group, {includeRelations: true}),
      },
    },
  })
  async getGroupsOfUserEnd(
    @param.path.number('userId') userId: number,
    @param.header.string('Authorization') token: string,
  ): Promise<SearchResponse> {
    //jwt
    const groupsOfUser = await this.userRepository.getGroupsOfUser(userId);
    return {
      groupsOfUser:
        groupsOfUser?.map(group => this.dtoMapper.mapGroup(group)) || [],
    };
  }

  @post('/search')
  @response(200, {
    description: 'Join or create group based on user location',
    content: {
      'application/json': {
        schema: getModelSchemaRef(SearchRequest),
      },
    },
  })
  async search(
    @requestBody({
      content: {
        'application/json': {
          schema: getModelSchemaRef(SearchRequest),
        },
      },
    })
    searchTerms: SearchRequest,
    @param.header.string('Authorization') token: string,
  ): Promise<SearchResponse> {
    //do jwt
    try {
      const user = await this.userRepository.getUserById(searchTerms.userId);
      await this.userRepository.canSearchForGroups(searchTerms.userId);
      let groupsOfUser: GroupWithRelations[] = await this.userRepository
        .groups(user.id)
        .find({
          include: ['members'],
        });
      const groupsInRange = await this.getGroupsInRange(searchTerms);
      const groupsFitting = this.searchingService.checkIfCharacterIsTaken(
        user,
        groupsInRange,
      );
      if (groupsFitting.length === 0) {
        if (
          this.searchingService.canCreateNewGroup(
            groupsOfUser,
            searchTerms.coordinates,
          )
        ) {
          await this.createNewGroup(searchTerms, user);
          groupsOfUser = await this.userRepository.getGroupsOfUser(
            searchTerms.userId,
          );
          return {
            groupsOfUser: groupsOfUser?.map(
              group => this.dtoMapper.mapGroup(group) || [],
            ),
          };
        } else {
          throw new HttpErrors.Conflict(
            'You already have open group in this area',
          );
        }
      } else {
        const bestGroup = this.searchingService.bestGroup(
          groupsFitting,
          searchTerms.coordinates,
        );
        await this.userRepository.groups(user.id).link(bestGroup.id);
        groupsOfUser = await this.userRepository.getGroupsOfUser(
          searchTerms.userId,
        );
        return {
          groupsOfUser: groupsOfUser?.map(
            group => this.dtoMapper.mapGroup(group) || [],
          ),
        };
      }
    } catch (error) {
      if (error instanceof ServiceError) {
        error.throwHttp();
      }
      throw new HttpErrors.InternalServerError('something went wrong');
    }
  }

  async getGroupsInRange(
    searchTerms: SearchRequest,
  ): Promise<GroupWithRelations[]> {
    const userCords: Coordinates = searchTerms.coordinates;
    const cordsBoundingBox = this.cordsHelper.boundingBoxCords(userCords);
    const groupsInBoundingBox = await this.groupRepository.find({
      where: {
        latitude: {between: [cordsBoundingBox.minLat, cordsBoundingBox.maxLat]},
        longitude: {
          between: [cordsBoundingBox.minLon, cordsBoundingBox.maxLon],
        },
      },
      include: [
        {
          relation: 'members',
          scope: {
            include: [{relation: 'profile'}],
          },
        },
      ],
    });
    return this.searchingService.getGroupsInRange(
      groupsInBoundingBox,
      userCords,
    );
  }

  async createNewGroup(
    searchTerms: SearchRequest,
    user: FriendsUserWithRelations,
  ) {
    const cords: Coordinates = searchTerms.coordinates;

    const added = await this.groupRepository.create({
      name: 'NamePlaceholder - to change',
      latitude: cords.latitude,
      longitude: cords.longitude,
      createdAt: new Date(),
    });

    await this.groupRepository.members(added.id).link(user.id);

    return this.groupRepository.findById(added.id, {
      include: [
        {
          relation: 'members',
          scope: {
            include: [{relation: 'profile'}],
          },
        },
      ],
    });
  }

  @del('/groups/{groupId}/{userId}')
  @response(204, {
    description: 'Group successfully deleted',
  })
  async deleteMemberFromGroup(
    @param.path.number('groupId') groupId: number,
    @param.path.number('userId') userId: number,
  ): Promise<void> {
    const group = await this.groupRepository.findById(groupId);

    if (!group) {
      throw new HttpErrors.NotFound(`Group with id ${groupId} not found`);
    }

    const link = await this.friendGroupRepository.findOne({
      where: {
        groupId: groupId,
        userId: userId,
      },
    });

    if (!link) {
      throw new HttpErrors.NotFound(
        '`User with id ${userId} is not a member of the group with id ${groupId}`',
      );
    }

    await this.friendGroupRepository.deleteById(link.id);

    const remainingMembers = await this.friendGroupRepository.find({
      where: {
        groupId: groupId,
      },
    });

    if (remainingMembers.length === 0) {
      await this.groupRepository.deleteById(groupId);
    }
  }

  @post('/groups/{groupId}/chat')
  @response(201, {
    description: 'Message added to the chat',
    content: {
      'application/json': {
        schema: getModelSchemaRef(Message),
      },
    },
  })
  async postMessage(
    @param.path.number('groupId') groupId: number,
    @requestBody({
      'application/json': {
        schema: getModelSchemaRef(PostMessageRequest),
      },
    })
    message: PostMessageRequest,
  ): Promise<GroupChatResponse> {
    if (!(await this.groupRepository.exists(groupId))) {
      throw new HttpErrors.NotFound('Group does not exist');
    }

    const isMember = await this.friendGroupRepository.findOne({
      where: {
        groupId: groupId,
        userId: message.userId,
      },
    });

    if (!isMember) {
      throw new HttpErrors.Forbidden('User is not a member of this group');
    }

    await this.messageRepository.create({
      userId: message.userId,
      postedAt: new Date(),
      message: message.message,
      groupId: groupId,
    });

    const groupMessages = await this.groupRepository.chat(groupId).find({
      order: ['postedAt'],
      limit: 50,
    });

    return this.dtoMapper.mapChat(groupMessages, groupId);
  }

  @get('/groups/{groupId}/chat')
  @response(200, {
    description: "Group's chat",
    content: {
      'application/json': {
        schema: getModelSchemaRef(GroupChatResponse),
      },
    },
  })
  async getGroupChat(
    @param.path.number('groupId') groupId: number,
  ): Promise<GroupChatResponse> {
    const groupMessages = await this.groupRepository.chat(groupId).find({
      order: ['postedAt DESC'],
      limit: 50,
    });
    return this.dtoMapper.mapChat(groupMessages, groupId);
  }
}
