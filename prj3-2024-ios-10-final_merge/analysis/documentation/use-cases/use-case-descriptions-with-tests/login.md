# Log into existing account

---
## Description: User logs into their existing account
| **Name:**          | Log into account                                                                         |
|--------------------|------------------------------------------------------------------------------------------|
| **Actor:**         | User                                                                                     |
| **Description:**   | Actor logs into an existing account                                                      |
| **Pre-condition:** | Actor has already created an account                                                     |
| **Scenario:**      |                                                                                          |
|                    | 1. Actor opens the application.                                                          |
|                    | 2. System displays login screen and asks for login data                                  |
|                    | 3. Actor inputs required information and confirms it                                     |
|                    | 4. System checks inputted information and logs actor into their account                  |
|                    | 5. Actor is redirected to home screen                                                    |
| **Result:**        | An actor has successfully logged into their account                                      |
| **Exceptions:**    | 3. User info does not match registered data - return to step 2 and display error message |
|                    | 3. Email isn't registered -> account doesn't exist - return to step 2                    |

## Test Scenarios:

| **Name:**                                                       | Log into account                                                                       |
|-----------------------------------------------------------------|----------------------------------------------------------------------------------------|
| **Actor:**                                                      | User                                                                                   |
| **Description:**                                                | Actor logs into an existing account                                                    |                                                                 |
| **Pre-condition:**                                              | Actor has already created an account                                                   |
| **Scenario:**                                                   |                                                                                        |
|                                                                 | 1. Actor opens the application.                                                        |
|                                                                 | 2. System asks for email address, password, and date of birth                          |
|                                                                 | 3. Actor inputs data and clicks on Login -> (janedoe@gmail.com - Password: Jane1234)   |
|                                                                 | 4. System checks login details.                                                        | 
|                                                                 | 5. If details are correct, system logs actor in                                        |
| **Result:**                                                     | The actor has successfully logged in                                                   |
| **Exceptions:**                                                 | 3 - Email doesn’t match records → account doesn’t exist - scenario returns to step 1   |
|                                                                 | 3 - Password doesn’t match records - scenario returns to step 1                        |