import {inject} from '@loopback/core';
import {DefaultCrudRepository} from '@loopback/repository';
import {FriendsDbDataSource} from '../datasources';
import {Image, ImageRelations} from '../models';

export class ImageRepository extends DefaultCrudRepository<
  Image,
  typeof Image.prototype.id,
  ImageRelations
> {
  constructor(
    @inject('datasources.friends_db') dataSource: FriendsDbDataSource,
  ) {
    super(Image, dataSource);
  }
}
