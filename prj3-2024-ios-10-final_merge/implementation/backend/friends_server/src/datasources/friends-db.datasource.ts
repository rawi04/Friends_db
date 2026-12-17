import {inject, lifeCycleObserver, LifeCycleObserver} from '@loopback/core';
import {juggler} from '@loopback/repository';

// Database settings come from the environment, never from source code.
// DATABASE_URL wins; otherwise the local docker-compose database, whose
// role and database are created by initsql/init.sql.
const env = process.env;
const config = {
  name: 'friends_db',
  connector: 'postgresql',
  url:
    env.DATABASE_URL ??
    `postgresql://${env.DB_USER ?? 'friends_user'}:${env.DB_PASSWORD ?? 'friends_password'}@${env.DB_HOST ?? 'localhost'}:${env.DB_PORT ?? '5432'}/${env.DB_NAME ?? 'friends_db'}`,
  ssl: env.DATABASE_SSL === 'true' ? {rejectUnauthorized: false} : false,
};

// Observe application's life cycle to disconnect the datasource when
// application is stopped. This allows the application to be shut down
// gracefully. The `stop()` method is inherited from `juggler.DataSource`.
// Learn more at https://loopback.io/doc/en/lb4/Life-cycle.html
@lifeCycleObserver('datasource')
export class FriendsDbDataSource extends juggler.DataSource
  implements LifeCycleObserver {
  static dataSourceName = 'friends_db';
  static readonly defaultConfig = config;

  constructor(
    @inject('datasources.config.friends_db', {optional: true})
    dsConfig: object = config,
  ) {
    super(dsConfig);
  }
}
