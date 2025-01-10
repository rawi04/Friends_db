# Send Group Message

---

## Description:

| **Name:**                      | Send Group Message                         |
|--------------------------------|----------------------------------------|
| **Actor:**                    | User                         |
| **Description:**              | User sends a group messahe   |
| **Pre-condition:**            | To be logged in |
| **Scenario:**                 |                                      |
|                                | 1. User navigates to the messages page |
|                                | 2. User clicks on the desired group  |
|                                | 3. System displays group chat |
|                                | 4. User enters a message |
|                                | 5. User indicates to send message |
|                                | 6. System notifies other group chat members about the message |
| **Result:**                   | The user has send a group chat message |
| **Exceptions:**                 | 6. System does not send a notification if no message is entered |

## Test Scenarios:

|**Name:**                     | Send Group Message                                                                                                                             |
|------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------|
| **Scenario:**                |                                                                                                                                           |
|                              | 1. User navigates to the mesage page                                                                                             |
|                              | 2. User clicks on the "test" group chat                 |
|                              | 3. System displays the "test" group chat                                                                     |
|                              | 4. User enters message "hi"                                                                                  |
|                              | 5. User indicates to send the message                                                                              |
|                              | 6. System notifies all other group chat members                                                                           |
| **Result:**                  | The user has successfully sent a group chat message                                                                                     |


---

|**Name:**                     | Send Group Message                                                                                                                             |
|------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------|
| **Scenario:**                |                                                                                                                                           |
|                              | 1. User navigates to the mesage page                                                                                             |
|                              | 2. User clicks on the "test" group chat                 |
|                              | 3. System displays the "test" group chat                                                                     |
|                              | 4. User enters message ""                                                                                  |
|                              | 5. User indicates to send the message                                                                              |
| **Result:**                  | System does not notify other members since no message was entered                                                                                          |
