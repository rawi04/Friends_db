import {Client, expect} from '@loopback/testlab';
import {FriendsServerApplication} from '../../application';
import {setupApplication} from '../acceptance/test-helper';
// import {emptyDatabase, populateHobbies} from '../datasource/db-helpers.helpers';

describe('Register controller tests', () => {
  let app: FriendsServerApplication;
  let client: Client;

  before('setupApplication', async () => {
    ({app, client} = await setupApplication());
  });

  after(async () => {
    await app.stop();
  });

  // beforeEach(async () => {
  //   await emptyDatabase();
  //   await populateHobbies();
  // });

  it('create new user', async () => {
    const request = {
      email: 'tetetet@test.com',
      password: 'Password2!',
      dob: '1995-11-20',
    };
    const response = await client.post('/register').send(request).expect(200);
    console.log(response);
    expect(response.body).to.have.property('id', 'email', 'password');
    expect(response.body.id).to.equal(1);
    expect(response.body.email).to.equal(request.email);
  });
});
