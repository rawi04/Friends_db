# Log into the application

---
## Description:
|**Name:**                     | Log into the application                                                                             |
|------------------------------|------------------------------------------------------------------------------------------------------|
| **Actor:**                   | Employee                                                                                             |
| **Description:**             | Employee logs into the application                                                                   |
| **Pre-condition:**           | Employee needs to have a registered account                                                          |
| **Scenario:**                |                                                                                                      |
|                              | 1. Actor opens the application.                                                                      |
|                              | 2. System responds by displaying the login screen.                                                   |
|                              | 3. Actor inputs necessary account information to login.                                              |
|                              | 4. Actor indicates all information is put in and they want to get logged in.                         |
|                              | 5. System checks inputted information.                                                               |
|                              | 6. System checks the role of the employee.                                                           |
|                              | 7. System redirects the actor to the designated homepage of the application according to their role. |
| **Result:**                  | An employee has been successfully logged in.                                                         |
| **Exceptions:**              | 5. If inputted information is incorrect or field is empty                                            |
|                              | 5.1 System responds by taking the actor back to step 2 and displays an error message.                |
|**Extensions:**               | None                                                                                                 |

## Test Scenarios:

|**Name:**                     | Log into the application                                                                                                                  |
|------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------|
| **Scenario:**                |                                                                                                                                           |
|                              | 1. Actor opens the application.                                                                                                           |
|                              | 2. System responds by displaying the login screen.                                                                                        |
|                              | 3. Actor inputs necessary account information to login.                 ( Username: AccountMan003 - Password: ILoveKPI! )                 |
|                              | 4. Actor indicates all information is put in and they want to get logged in.                                                              |
|                              | 5. System checks inputted information. ( Information = correct )                                                                          |
|                              | 6. System checks the role of the employee. ( Role = Account Manager )                                                                     |
|                              | 7. System redirects the actor to the designated homepage of the application according to their role. ( Redirects to Management Dashboard )|
| **Result:**                  | The employee has been successfully logged into their Account Manager account.                                                             |