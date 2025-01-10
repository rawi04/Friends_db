import {BootMixin} from '@loopback/boot';
import {ApplicationConfig} from '@loopback/core';
import {juggler, RepositoryMixin} from '@loopback/repository';
import {RestApplication, RestBindings} from '@loopback/rest';
import { RestExplorerBindings, RestExplorerComponent } from '@loopback/rest-explorer';
import {ServiceMixin} from '@loopback/service-proxy';
import path from 'path';
import {MySequence} from './sequence';
import {Hasher, ImageHandler, Validator} from './services/';

import {FriendsDbDataSource} from './datasources';

import {CoordinatesHelper} from './services/coordinates-helper.service';
import {DtoMapper} from './services/dto-mapper.service';
import {GroupSearchingService} from './services/group-searching.service';
import {JwtService} from './services/jwt.service';
import { FileNameService } from './services/images/filename.service';
import { PasswordService } from './services/password.service';

export {ApplicationConfig};

export class FriendsServerApplication extends BootMixin(
  ServiceMixin(RepositoryMixin(RestApplication)),
) {
  constructor(options: ApplicationConfig = {}) {
    super(options);
    this.bind('datasources.friends_db').toClass(FriendsDbDataSource);
    // Set up the custom sequence
    this.sequence(MySequence);

    // Set up default home page
    this.static('/', path.join(__dirname, '../public'));

    // Customize @loopback/rest-explorer configuration here
    this.configure(RestExplorerBindings.COMPONENT).to({
      path: '/explorer',
    });
    this.component(RestExplorerComponent);

    this.projectRoot = __dirname;

    // Customize @loopback/boot Booter Conventions here
    this.bind('services.Validator').toClass(Validator);
    this.bind('services.Hasher').toClass(Hasher);
    this.bind('services.JWT').toClass(JwtService);
    this.bind('services.jwt').toClass(JwtService);
    this.bind('services.CoordinatesHelper').toClass(CoordinatesHelper);
    this.bind('services.GroupSearchingService').toClass(GroupSearchingService);
    this.bind('services.DtoMapper').toClass(DtoMapper);
    this.bind('services.images.FileNameService').toClass(FileNameService);
    this.bind('services.images.ImageHandler').toClass(ImageHandler);
    this.bind('services.password').toClass(PasswordService);
  }
}
