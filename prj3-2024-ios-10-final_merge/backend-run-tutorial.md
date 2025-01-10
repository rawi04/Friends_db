# HOW TO RUN BACKEND

Navigate to your prj3-ios-group10/implementation/backend/friends_server

## DOCKER DB:

Create docker postgres database container:\
`docker compose up -d`

<em>Those commands are to delete container if u want to restart it</em>\
To remove the container with all persisted data:\
`docker compose down -v`

To remove the container but keeping persisted data:\
`docker compose down`

<strong>Common problems and fixes: </strong>

- Error about environmental variables - make sure that in root folder <em>/friends_server</em> there is <em>.env</em> file containing followong code:

```
POSTGRES_USER=friends_user
POSTGRES_PASSWORD=friends_password
```

## SERVER:

To run the server follow commands:

Build the project:\
`npm run build`

Install dependencies of the project:\
`npm install`

Let server create database tables:\
`npm run migrate`

Start the server:\
`npm start`

<em>If u already have server builded and migrated, and there was no changes in backend, its enough if you just run:</em> \
`npm start`
