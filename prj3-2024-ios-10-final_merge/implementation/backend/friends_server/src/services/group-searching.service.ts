import {inject} from '@loopback/core';
import {Coordinates} from '../dtos/global/coordinates.model';
import {FriendsUserWithRelations, GroupWithRelations} from '../models';
import {CoordinatesHelper} from './coordinates-helper.service';

export class GroupSearchingService {
  constructor(
    @inject('services.CoordinatesHelper')
    private cordsHelper: CoordinatesHelper,
  ) {}

  getGroupsInRange(
    groupsToFilter: GroupWithRelations[],
    pointCords: Coordinates,
  ): GroupWithRelations[] {
    const groupsInRange: GroupWithRelations[] = [];

    for (const group of groupsToFilter) {
      const groupCords: Coordinates = {
        latitude: group.latitude,
        longitude: group.longitude,
      };
      const distance: number = this.cordsHelper.distance(
        groupCords,
        pointCords,
      );
      if (distance <= 10) {
        groupsInRange.push(group);
      }
    }

    return groupsInRange;
  }

  checkIfCharacterIsTaken(
    user: FriendsUserWithRelations,
    groupsInRange: GroupWithRelations[],
  ): GroupWithRelations[] {
    const userChar = user?.profile.character;

    const groupsFitting = [];

    for (const group of groupsInRange) {
      let isTaken: boolean = false;
      let isUserMember: boolean = false;
      for (const member of group.members) {
        if (member.profile.character === userChar) {
          isTaken = true;
        }
        if (member.id === user.id) {
          isUserMember = true;
        }
      }
      if (!isTaken && !isUserMember) {
        groupsFitting.push(group);
      }
    }

    return groupsFitting;
  }

  bestGroup(
    groups: GroupWithRelations[],
    userCords: Coordinates,
  ): GroupWithRelations {
    const maxMemberCount = Math.max(
      ...groups.map(group => group.members?.length || 0),
    );

    const groupsWithMaxMembers = groups.filter(
      group => (group.members?.length || 0) === maxMemberCount,
    );

    if (groupsWithMaxMembers.length === 1) {
      return groupsWithMaxMembers[0];
    }

    let closestGroup: GroupWithRelations = groupsWithMaxMembers[0];
    let smallestDistance = Infinity;

    for (const group of groupsWithMaxMembers) {
      const groupCords: Coordinates = {
        latitude: group.latitude,
        longitude: group.longitude,
      };

      const distance = this.cordsHelper.distance(groupCords, userCords);
      if (distance < smallestDistance) {
        smallestDistance = distance;
        closestGroup = group;
      }
    }
    return closestGroup;
  }

  canCreateNewGroup(
    groupsOfUser: GroupWithRelations[],
    userCords: Coordinates,
  ): boolean {
    const singleMemberGroups = groupsOfUser.filter(
      group => group.members?.length === 1,
    );

    if (singleMemberGroups.length === 0) {
      return true;
    }

    const singleMemberGroupsInRange: GroupWithRelations[] = [];

    for (const group of singleMemberGroups) {
      const groupCords: Coordinates = {
        latitude: group.latitude,
        longitude: group.longitude,
      };
      const distance = this.cordsHelper.distance(groupCords, userCords);
      if (distance <= 5) {
        singleMemberGroupsInRange.push(group);
      }
    }

    if (singleMemberGroupsInRange.length === 0) {
      return true;
    }
    
    return false;
  }
}
