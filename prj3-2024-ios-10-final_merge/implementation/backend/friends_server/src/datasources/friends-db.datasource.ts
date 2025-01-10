import {inject, lifeCycleObserver, LifeCycleObserver} from '@loopback/core';
import {juggler} from '@loopback/repository';

const config = {
  name: 'friends_db_pm8c',
  connector: 'postgresql',
  url: 'postgresql://friends_db_pm8c_user:REMOVED@dpg-ctug0frv2p9s738ram30-a.frankfurt-postgres.render.com/friends_db_pm8c',
  ssl: true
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
