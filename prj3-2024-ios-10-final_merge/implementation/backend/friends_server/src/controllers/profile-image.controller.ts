import { repository } from '@loopback/repository';
import { param, get, getModelSchemaRef, requestBody, patch, HttpErrors, del } from '@loopback/rest';
import { Profile, Image, FriendsUser } from '../models';
import { ImageRepository, ProfileRepository } from '../repositories';

export class ProfileImageController {
  constructor(
    @repository(ProfileRepository) private profileRepository: ProfileRepository,
    @repository(ImageRepository) private imageRepository: ImageRepository,
  ) { }

  @get('/profiles/{profileId}/profilePic', {
    responses: {
      '200': {
        description: 'Profile Image belonging to Profile',
        content: {
          'application/json': {
            schema: getModelSchemaRef(Image),
          },
        },
      },
    },
  })
  async getProfilePic(
    @param.path.number('profileId') id: typeof Profile.prototype.id,
  ): Promise<Image> {
    return this.profileRepository.profilePic(id);
  }

  @get('/profiles/{profileId}/headerPic', {
    responses: {
      '200': {
        description: 'Header Image belonging to Profile',
        content: {
          'application/json': {
            schema: getModelSchemaRef(Image),
          },
        },
      },
    },
  })
  async getHeaderPic(
    @param.path.number('profileId') id: typeof Profile.prototype.id,
  ): Promise<Image> {
    return this.profileRepository.headerPic(id);
  }

  @patch('profiles/{profileId}/set/profilePic/{imageId}', {
    responses: {
      '204': {
        description: 'Update profile picture success',
        },
      },
      '404': {
        description: 'User/Profile/Image not found'
      }
  })
  async updateProfilePic(
    @param.path.number('profileId') profileId: typeof Profile.prototype.id,
    @param.path.number('imageId') imageId: typeof Image.prototype.id,
    //add jwt
  ){
    try{
      const profile = await this.profileRepository.findById(profileId);
      if (!profile) {
        throw new HttpErrors.NotFound('Profile not found for the given profileId');
      }

      const image = await this.imageRepository.findOne({
        where: {id: imageId, userId: profile.userId},
      });
      if(!image){
        throw new HttpErrors.NotFound('Image not found or does not belong to user')
      }

      await this.profileRepository.updateById(profile.id, {profilePicId: imageId});
      return {message: `Profile picture updated to image ID: ${imageId}`};
    } catch (error) {
      console.log(error);
      throw new HttpErrors.InternalServerError(`Error updating profile picture: ${error.message}`);
    }
  }

  @patch('profiles/{profileId}/set/headerPic/{imageId}', {
    responses: {
      '204': {
        description: 'Update header picture success',
        },
      },
      '404': {
        description: 'User/Profile/Image not found'
      }
  })
  async updateHeaderPic(
    @param.path.number('profileId') profileId: typeof Profile.prototype.id,
    @param.path.number('imageId') imageId: typeof Image.prototype.id,
    //add jwt
  ){
    try{
      const profile = await this.profileRepository.findById(profileId);
      if (!profile) {
        throw new HttpErrors.NotFound('Profile not found for the given profileId');
      }

      const image = await this.imageRepository.findOne({
        where: {id: imageId, userId: profile.userId},
      });
      if(!image){
        throw new HttpErrors.NotFound('Image not found or does not belong to user')
      }

      await this.profileRepository.updateById(profile.id, {headerPicId: imageId});
      return {message: `Header picture updated to image ID: ${imageId}`}; 
    } catch (error) {
      console.log(error);
      throw new HttpErrors.InternalServerError(`Error updating header picture: ${error.message}`);
    }
  }

  //awaiting for default profile pic implementation
  @patch('profiles/{profileId}/delete/profilePic', {
    responses: {
      '204': {
        description: 'Profile pic successfully removed',
      },
      '404': {
        description: 'User or profile not found',
      },
    },
  })
  async deleteProfilePic(
    @param.path.number('profileId') profileId: typeof Profile.prototype.id,
  ) {
    try{
      const profile = await this.profileRepository.findById(profileId);
      if (!profile) {
        throw new HttpErrors.NotFound('Profile not found for the given profileId');
      }

      // implement default 
      const defaultPicId = 100;

      await this.profileRepository.updateById(profile.id, {profilePicId: defaultPicId});
      return {message: `Profile picture updated to image ID: ${defaultPicId}`};
    } catch (error) {
      console.error(error);
      throw new HttpErrors.InternalServerError(
        `Error deleting profile picture: ${error.message}`,
      );
    }
  }
  
  //same here
  @patch('profiles/{profileId}/delete/headerPic', {
    responses: {
      '204': {
        description: 'Header pic successfully removed',
      },
      '404': {
        description: 'User or profile not found',
      },
    },
  })
  async deleteHeaderPic(
    @param.path.number('profileId') profileId: typeof Profile.prototype.id,
  ) {
    try{
      const profile = await this.profileRepository.findById(profileId);
      if (!profile) {
        throw new HttpErrors.NotFound('Profile not found for the given profileId');
      }

      // implement default 
      const defaultPicId = 100;

      await this.profileRepository.updateById(profile.id, {headerPicId: defaultPicId});
      return {message: `Header picture updated to image ID: ${defaultPicId}`}; 
    } catch (error) {
      console.error(error);
      throw new HttpErrors.InternalServerError(
        `Error deleting header picture: ${error.message}`,
      );
    }
  }
}
