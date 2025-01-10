# ENDPOINTS DESCRIPTION

**IMPORTANT:**
This can have bugs. If you found any, please first test it with curl, postman or api explorer in web browser. If bug persist there, send it to me in format:\
**My request:**\
Headers: your-headers\
Body:\
{\
"your" : "body"\
}\
**Response**\
{\
"response you" : "got (probably error)"\
}\
**Description**: tell me whats wrong.

## Table of Contents:

1. [Register](#register)
2. [Login](#login)
3. [Profile](#profile)
4. [Hobbies](#hobby)
5. [Settings](#settings)
6. [Groups](#groups)
7. [Files](#files)

## 1. REGISTER: <a name="register"></a>

### 1.1 POST /register:

Endpoind used to register new app user

**Required headers:**

- **Content-Type** : "application/json"

#### REQUEST json body:

```
{
  "email": "string",
  "password": "string",
  "dob": "2024-11-06"
}
```

**Required:** email, password, dob

**TIP:** _dob_ needs to be in format _YYYY-MM-DD_ and it is a string.

#### Success 200OK response body:

```
{
    "id": 13,
    "email": "test2@test2.com",
    "password": "$2b$08$pwCaqPaJL1Xz9xgMcLol0u0SFSIF4eclxJyTe7WMhMnsVHVz0O/TK",
    "dob": "1995-01-01T00:00:00.000Z"
}
```

#### Common error responses:

- **409 Conflict**: user of this email is already registered - email must be unique.
- **422 Unprocessable Entity**: request is missing values - email, password and dob are required.
- **400 Bad request**: email is in wrong format, password doesn't satisfy requirements, date is in wrong format or user is not old enough.

## 2. LOGIN <a name="login"></a>

### 2.1 POST /login

Endpoint to log user into application. Responds with token and userId, both need to be saved in front end cache. They will be required to access other endpoints.

**Required headers:**

- **Content-Type** : "application/json"

#### Request json body:

```
{
  "email": "string",
  "password": "string",
}
```

**Required**: email, password

#### Success 200OK response body:

```
{
    "userId": 13,
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6MTMsImVtYWlsIjoidGVzdDJAdGVzdDIuY29tIiwiaXNzIjoiaHR0cHM6Ly9mcmllbmRzZmluZGVyYXBwLmNvbSIsImlhdCI6MTczMjEyMzExOCwiZXhwIjoxNzMyMTI2NzE4LCJzdWIiOiIxMyJ9._qePBUB4m81lfWUWSgM83su-ugSZONXwo7z9xTjeFWo"
}
```

#### Common error responses:

- **404 Not Found**: user with this email doesn't exist
- **401 Unauthorized**: password is invalid
- **422 Unprocessable Entity**: one of the required values is missing

## 3 PROFILE <a name="profile"></a>

### 3.1 POST /profiles

Endpoint to create profile for a user. 

Profile can only be created after the creation of a user, and when a user already has a character assigned.

**Required Headers**

- **Content-Type** : "application/json"
- **Authorization** : "token-string"

#### Request json body:

```
{
    "userId" : 13,
    "name" : "TestName",
    "bio" : "testBio",
    "character" : "Monica",
    "hobbiesIds" : [1, 2, 3]
}
```

**Required:** userId, name

#### Success 200OK response body:

```
{
    "userId": 13,
    "profileId": 10,
    "name": "TestName",
    "bio": "testBio",
    "character": "Monica",
    "hobbiesIds": [
        1,
        2,
        3
    ]
}
```

#### Common error responses:

- **409 Conflict**: user with passed userId already has a profile
- **401 Unauthorized**: token is wrong OR token is expired OR userId for profile creation isn't the same as logged in userId - an user can only create a profile for themselves
- **422 Unprocessable Entity**: one of required values is missing
- **404 Not Found**: One of the specified hobbyIds doesn't exist in the database

### 3.2 GET /profiles/{userId}

Endpoint to get own and others profiles by userId.

**Required Headers**

- **Content-Type** : "application/json"
- **Authorization** : "token-string"

#### Request:

GET request - so doesn't have body. By placing userId integer in URL you get response of this user profile.

#### Success 200OK response body:

```
{
    "userId": 13,
    "profileId": 10,
    "name": "TestName",
    "bio": "testBio",
    "character": "Monica",
    "hobbiesIds": [
        1,
        2,
        3
    ]
}
```

#### Common error responses:

- **409 Conflict**: user with passed userId already has a profile
- **401 Unauthorized**: token is wrong OR token is expired
- **404 Not Found**: user of this userId doesn't exist in database

### 3.3 PUT /profiles/{userId}

Endpoint to update user profile. 

It is important to understand what PUT request is. It updates the whole object with new values (so if you only send one field, the rest of the values would be set up to null). 

So if you want to update only one field, you still need to fill up rest of fields with existing values that we obtain from the GET endpoint. (I think PATCH is not necessary as we're supposed to use DTO's for requests, but if PATCH can work better with frontend let me know and I will implement it.)

**Required Headers**

- **Content-Type** : "application/json"
- **Authorization** : "token-string"

#### REQUEST json body:

Scenario 1 request:

```
{
    "userId" : 13,
    "name" : "TestName",
    "bio" : "testBio",
    "character" : "Monica",
    "hobbiesIds" : [1, 2, 3]
}
```

Scenario 2 request:

```
{
    "userId": 13,
    "name": "UpdatedTest",
    "bio": "updatedBio"
}
```

**Required:** userId, name

#### Success 200OK response body:

Scenario 1 response:

```
{
    "userId": 13,
    "profileId": 10,
    "name": "TestName",
    "bio": "testBio",
    "character": "Monica",
    "hobbiesIds": [
        1,
        2,
        3
    ]
}
```

Scenario 2 response:

```
{
    "userId": 13,
    "profileId": 10,
    "name": "UpdatedTest",
    "bio": "updatedBio",
    "character": "null",
    "hobbiesIds": []
}
```

#### Common error responses:

- **401 Unauthorized**: token is wrong OR token is expired OR userId for profile update isn't the same as logged in userId - user can update only their own profile
- **422 Unprocessable Entity**: one of required values is missing
- **404 Not Found**: profile of userId doesn't exist in database OR passed hobbyId not found

## 4 HOBBY <a name="hobby"></a>

### 4.1 GET /hobbies

Endpoint for getting all the hobbies. You can save them on the front end to use them by ids later. No authorization, no headers requred.

#### Success 200OK response body:

```
[
    {
        "id": 1,
        "Description": "coding"
    },
    {
        "id": 2,
        "Description": "painting"
    },
    {
        "id": 3,
        "Description": "travel"
    },
    {
        "id": 4,
        "Description": "music"
    },
    {
        "id": 5,
        "Description": "football"
    },
    {
        "id": 6,
        "Description": "movies"
    }
]
```
## 5 SETTINGS <a name="settings"></a>

### 5.1 GET /settings/{userId}

Endpoint to get settings for a user. 

Settings are created upon profile creation. So far they only include a placeholder (canChangePassword) but planning on expanding functionality to include notifications, etc.

**Required Headers**

- **Content-Type** : "application/json"
- **Authorization** : "token-string"

#### Request JSON body:
No request body required. Use userId to retrieve settings.

#### Success 200OK response body:

```
{
    "userId": 13,
    "canChangePassword": true
}
```

#### Common error responses:

- **404 Not Found**: userId's settings not found
- **401 Unauthorized**: token is wrong OR token is expired 

### 5.2 POST /settings/{userId}/create

Endpoint to create instance of Settings schema for User. 

Must be triggered the first time User clicks on Settings tab.

**Required Headers**

- **Content-Type** : "application/json"
- **Authorization** : "token-string"

#### Request JSON body:
```
{

  "userId": 2,
  "canChangePassword": true
}
```
#### Success 200OK response body:
```
{
    "userId": 2,
    "canChangePassword": true
}
```

#### Common error responses:
- **401 Unauthorized**: token verification failed
- **404 not found**: user not found


### 5.3 PATCH /settings/{userId}/changePassword

Endpoint to change a User's password.

**Required Headers**
- **Content-Type**: "application/json"
- **Authorization**: "token-string"

#### Request JSON body:
```
{
    "oldPassword" : "oldPass123@",
    "newPassword" : "newPass123@"
}
```

#### Success 200OK response body:
```
{
    "message": "Password updated successfully"
}
```

#### Common error messages:
- **400 Bad Request**: Invalid old password
- **404 Not Found**: User not found

### 5.4 DEL /settings/{userId}/deleteAccount

Endpoint to permanently delete a user's account. 

Must implement some sort of check or validation in front end. 

**Required Headers**
- **Content-Type**: "application/json"
- **Authorization**: "token-string"

#### Request JSON body:
No content. 

#### Success 200OK response body:
```
{
    "message": "User successfully deleted"
}
```

#### Common error messages:
- **404 Not Found**: User not found


## 6. GROUPS: <a name="groups"></a>

### 6.1 POST /search:

Endpoint to search for a group to join or create a new group based on the user's location.

**Required headers:**

- **Authorization** : _Bearer {token}_

**Required body (JSON):**

```
{
  "userId": 123,
  "coordinates": {
    "latitude": 51.5074,
    "longitude": -0.1278
  }
}
```

**Required:**
- **userId**: The ID of the user making the request.
- **coordinates**: The latitude and longitude of the user.

#### Success 200OK response body:
```
{
  "id": 1,
  "name": "Group Name",
  "latitude": 51.5074,
  "longitude": -0.1278,
  "members": [
    {
      "id": 1,
      "email": "user@example.com",
      "profile": { ... }
    }
  ]
}
```

#### Common error responses:

- **404 Not Found**: User not found based on the provided **userId**.
- **409 Conflict**: User has already created a group in this area.
- **422 Unprocessable Entity**: Missing required fields or invalid data.


### 6.2 DELETE /groups/{groupId}/{userId}:

Endpoint to remove a user from a group. If the group becomes empty, it will be deleted.

**Required headers:**

- **Authorization** : _Bearer {token}_

**Path parameters:**

- **groupId**: The ID of the group.
- **userId**: The ID of the user to be removed from the group.

#### Success 204 No Content response:

- The user is successfully removed from the group.

#### Common error responses:

- **404 Not Found**: Group or user not found.
- **400 Bad Request**: Invalid or missing parameters.

### 6.3 POST /groups/{groupId}/chat:

Endpoint to post a message to a group's chat.

**Required headers:**

- **Authorization** : _Bearer {token}_

**Path parameters:**

- **groupId**: The ID of the group.

**Required body (JSON):**

```
{
  "userId": 123,
  "message": "Hello world!"
}
```

**Required:**
- **userId**: The ID of the user sending the message.
- **message**: The message content.

#### Success 201 Created response body:

```
{
  "id": 1,
  "userId": 123,
  "postedAt": "2024-12-05T14:30:00Z"
  "message": "Hello world!"
  "groupId": 3
}
```

#### Common error responses:

- **404 Not Found**: Group not found.
- **403 Forbidden**: User is not a member of the group.

### 6.4 GET /groups/{groupId}/chat:

Endpoint to retrieve the last 50 messages from a group’s chat.

**Required headers:**

- **Authorization** : _Bearer {token}_

**Path parameters:**

- **groupId**: The ID of the group.

#### Success 200 OK response body:

```
{
  "groupId": 123,
  "messages": [
    {
      "userId": 123,
      "postedAt": "2024-12-05T14:32:00.000Z",
      "message": "Hello world!",
    }
  ]
}
```

#### Common error responses:

- **404 Not Found**: Group not found.

## 7. FILES: <a name="files"></a>

### 7.1 DELETE /groups/{groupId}/{userId}:

Endpoint to remove a user from a group. If the group becomes empty, it will be deleted.

**Required headers:**

- **Authorization** : _Bearer {token}_

**Path parameters:**

- **groupId**: The ID of the group.
- **userId**: The ID of the user to be removed from the group.

#### Success 204 No Content response:

- The user is successfully removed from the group.

#### Common error responses:

- **404 Not Found**: Group or user not found.
- **400 Bad Request**: Invalid or missing parameters.