# Accept/Decline Search Results

---
## Description: User accepts a search result
| **Name:**          | Accept/Decline Invitation to Group                                                              |
|--------------------|-------------------------------------------------------------------------------------------------|
| **Actor:**         | User                                                                                            |
| **Description:**   | Actor receives an invitation to join a group and chooses whether to accept or decline           |
| **Pre-condition:** | Actor has an account and is logged in, has an assigned Role and already belongs to one group    |
| **Scenario:**      |                                                                                                 |
|                    | 1 - Actor indicates they want to search for groups in the vicinity that are missing his Role    |
|                    | 2 - System displays the results and matches user with available groups                          |
|                    | 3.a.1 - Actor accepts the invitation                                                            |
|                    | 3.a.2 - Actor is added to the group                                                             |
|                    | 3.b.1 - Actor declines the invitation                                                           |
|                    | 3.b.2 - Actor is not added to the group                                                         |
| **Result:**        | An actor has successfully created a new account                                                 |
| **Exceptions:**    | 2 - User is already registered in the maximum amount of groups (5) - scenario returns to step 1 |
|                    | 2 - There are no available groups in the vicinity - scenario returns to step 1                  |

## Test Scenarios:

| **Name:**          | Accept/Decline Invitation to Group                                                                                                                 |
|--------------------|----------------------------------------------------------------------------------------------------------------------------------------------------|
| **Actor:**         | User                                                                                                                                               |
| **Description:**   | Actor receives an invitation to join a group and chooses whether to accept or decline                                                              |
| **Pre-condition:** | Actor has an account and is logged in, has an assigned Role and already belongs to one group                                                       |
| **Scenario:**      |                                                                                                                                                    |
|                    | 1 - Actor indicates they want to search for groups in the vicinity that are missing his Role (25km radius, Role: Phoebe) (25km radius, Role: Joey) |
|                    | 2 - System displays the results and matches user with available groups                                                                             |
|                    | 3.a.1 - Actor accepts the invitation                                                                                                               |
|                    | 3.a.2 - Actor is added to the group                                                                                                                |
|                    | 3.b.1 - Actor declines the invitation                                                                                                              |
|                    | 3.b.2 - Actor is not added to the group                                                                                                            |
| **Result:**        | An actor has successfully created a new account                                                                                                    |
| **Exceptions:**    | 2 - User is already registered in the maximum amount of groups (5) - scenario returns to step 1                                                    |
|                    | 2 - There are no available groups in the vicinity - scenario returns to step 1                                                                     |
