import {Entity, hasMany, hasOne, model, property} from '@loopback/repository';
import {FriendGroup} from './friend-group.model';
import {Group} from './group.model';
import {Profile} from './profile.model';
import {Settings} from './settings.model';
import {Image} from './image.model';

@model()
export class FriendsUser extends Entity {
  @property({
    type: 'number',
    id: true,
    generated: true,
  })
  id: number;

  @property({
    type: 'string',
    required: true,
    index: {
      unique: true,
    },
  })
  email: string;

  @property({
    type: 'string',
    required: true,
  })
  password: string;

  @property({
    type: 'date',
    required: true,
    jsonSchema: {
      format: 'date',
    },
  })
  dob: Date;

  @hasOne(() => Profile, {keyTo: 'userId', name: 'profile'})
  profile: Profile;

  @hasMany(() => Group, {
    through: {
      model: () => FriendGroup,
      keyFrom: 'userId',
      keyTo: 'groupId',
    },
    name: 'groups',
  })
  groups: Group[];

  @hasOne(() => Settings, {keyTo: 'friendsUserId'})
  settings: Settings;

  @hasMany(() => Image, {keyTo: 'userId', name: 'profilePic'})
  profilePic: Image[];

  @hasMany(() => Image, {keyTo: 'userId', name: 'headerPic'})
  headerPic: Image[];

  constructor(data?: Partial<FriendsUser>) {
    super(data);
  }
}

export interface FriendsUserRelations {
  // describe navigational properties here
}

export type FriendsUserWithRelations = FriendsUser & FriendsUserRelations;
