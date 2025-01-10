import {GroupChatResponse} from '../dtos/groups/group_chat_response.dto';
import {GroupResponse} from '../dtos/groups/group_response.dto';
import {MemberResponse} from '../dtos/groups/member_response.dto';
import {ProfileResponse} from '../dtos/groups/profile_response.dto';
import {
  FriendsUserWithRelations,
  GroupWithRelations,
  Message,
  Profile,
} from '../models';

export class DtoMapper {
  mapGroup(group: GroupWithRelations): GroupResponse {
    return {
      id: group.id,
      name: group.name,
      coordinates: {
        latitude: group.latitude,
        longitude: group.longitude,
      },
      createdAt: group.createdAt,
      members: group.members?.map(member => this.mapMember(member)) || [],
    };
  }

  mapMember(member: FriendsUserWithRelations): MemberResponse {
    return {
      id: member.id,
      dob: member.dob,
      profile: this.mapProfile(member.profile),
    };
  }

  mapProfile(profile: Profile): ProfileResponse {
    return {
      name: profile.name,
      bio: profile.bio ?? '',
      character: profile.character ? String(profile.character) : null,
      hobbiesIds: profile.hobbies?.map(hobby => hobby.id) || [],
    };
  }

  mapChat(messages: Message[], groupId: number): GroupChatResponse {
    return {
      groupId: groupId,
      messages: messages.map(msg => ({
        userId: msg.userId,
        postedAt: msg.postedAt,
        message: msg.message,
      })),
    };
  }
}
