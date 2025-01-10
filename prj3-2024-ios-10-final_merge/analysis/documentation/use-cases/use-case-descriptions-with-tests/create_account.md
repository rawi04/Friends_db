# Create a new account

---
## Description: User creates a new account
| **Name:**          | Create new account in application                                                          |
|--------------------|--------------------------------------------------------------------------------------------|
| **Actor:**         | User                                                                                       |
| **Description:**   | Actor creates a new account                                                                |
| **Pre-condition:** | Actor has already downloaded the app                                                       |
| **Scenario:**      |                                                                                            |
|                    | 1. Actor opens the application.                                                            |
|                    | 2. System displays register screen and asks for email address, password, and date of birth |
|                    | 3. Actor inputs required information and confirms it                                       |
|                    | 4. System checks inputted information and creates account                                  |
|                    | 5. Actor is redirected to home screen                                                      |
| **Result:**        | An actor has successfully created a new account                                            |
| **Exceptions:**    | 3. User info does not match requirements - return to step 2                                |
|                    | 3. User is younger than the allowed age - return to step 2                                 |
|                    | 3. Email is already in use - return to step 2                                              |

## Test Scenarios:

| **Name:**          | Create new account in application                                                     |
|--------------------|---------------------------------------------------------------------------------------|
| **Actor:**         | User                                                                                  |
| **Description:**   | Actor creates a new account                                                           |                                                                 |
| **Pre-condition:** | Actor has already downloaded the app                                                  |
| **Scenario:**      |                                                                                       |
|                    | 1. Actor opens the application.                                                       |
|                    | 2. System asks for email address, password, and date of birth                         |
|                    | 3. Actor inputs data -> ( Username: JaneDoe - Password: Jane1234, D.O.B.: 24/3/2000 ) |
|                    | 4. Actor indicates all information is put in and they want to get logged in.          |
|                    | 5. System checks inputted information.                                                |
|                    | 6. System creates new account and redirects actor to home page                        |
| **Result:**        | The actor has successfully created a new account                                      |
| **Exceptions:**    | 3. User info does not match requirements - return to step 2                           |
|                    | 3. User is younger than the allowed age - return to step 2                            |
|                    | 3. Email is already in use - return to step 2                                         |