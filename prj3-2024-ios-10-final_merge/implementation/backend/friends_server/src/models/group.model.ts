import {Entity, hasMany, model, property} from '@loopback/repository';
import {FriendGroup} from './friend-group.model';
import {FriendsUser} from './friends-user.model';
import {Message} from './message.model';
@model()
export class Group extends Entity {
  @property({
    type: 'number',
    id: true,
    generated: true,
  })
  id: number;

  @property({
    type: 'string',
    required: true,
  })
  name: string;

  @property({
    type: 'number',
    required: true,
    postgresql: {
      dataType: 'double precision',
    },
  })
  latitude: number;

  @property({
    type: 'number',
    required: true,
    postgresql: {
      dataType: 'double precision',
    },
  })
  longitude: number;

  @property({
    type: 'date',
  })
  createdAt: Date;

  @hasMany(() => FriendsUser, {
    through: {
      model: () => FriendGroup,
      keyFrom: 'groupId',
      keyTo: 'userId',
    },
    name: 'members',
  })
  members: FriendsUser[];

  @hasMany(() => Message, {keyTo: 'groupId'})
  chat: Message[];

  constructor(data?: Partial<Group>) {
    super(data);
  }
}

export interface GroupRelations {
  // describe navigational properties here
  members?: FriendsUser[];
  chat?: Message[];
}

export type GroupWithRelations = Group & GroupRelations;
