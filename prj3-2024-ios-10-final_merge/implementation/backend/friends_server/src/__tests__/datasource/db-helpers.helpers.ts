// import {
//   FriendsUserRepository,
//   HobbyRepository,
//   ProfileHobbyRepository,
//   ProfileRepository,
//   SettingsRepository,
// } from '../../repositories';
// import {testdb} from '../fixtures/datasources/testdb.datasource';

// export async function emptyDatabase() {
//   let userRepository: FriendsUserRepository;
//   let hobbyRepository: HobbyRepository;
//   let profileRepository: ProfileRepository;
//   let profileHobbyRepository: ProfileHobbyRepository;
//   let settingsRepository: SettingsRepository;

//   const userRepository = new FriendsUserRepository(
//     testdb,
//     async () => profileRepository,
//     async () => settingsRepository,
//   );

//   hobbyRepository = new HobbyRepository(testdb);
//   profileRepository = new ProfileRepository(
//     testdb,
//     async () => userRepository,
//     async () => hobbyRepository,
//     async () => profileHobbyRepository,
//   );
//   profileHobbyRepository = new ProfileHobbyRepository(testdb);
//   await profileHobbyRepository.deleteAll();
//   await hobbyRepository.deleteAll();
//   await profileRepository.deleteAll();
//   await userRepository.deleteAll();
// }

// export async function populateHobbies() {
//   const hobbyRepository = new HobbyRepository(testdb);
//   await hobbyRepository.create({
//     Description: 'hobby1',
//   });
//   await hobbyRepository.create({
//     Description: 'hobby2',
//   });
//   await hobbyRepository.create({
//     Description: 'hobby3',
//   });
//   await hobbyRepository.create({
//     Description: 'hobby4',
//   });
//   await hobbyRepository.create({
//     Description: 'hobby5',
//   });
//   await hobbyRepository.create({
//     Description: 'hobby6',
//   });
//   await hobbyRepository.create({
//     Description: 'hobby7',
//   });
//   await hobbyRepository.create({
//     Description: 'hobby8',
//   });
// }
