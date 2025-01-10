create role friends_user with login password 'friends_password';
create database friends_db owner friends_user;
grant all privileges on database friends_db to friends_user;
