


## Scenario: **Start Event**
| Name | Start event |
| --- | --- |
| **Actor** | User |
| **Description** | Actor starts an event |
| **Pre-condition** | Actor has downloaded the app and successfully created an account |
| **Scenario** | 1. Actor chooses to create a new event <br> 2. System asks for the name of event, date, and location <br> 3. Actor enters required information and posts the event <br> 4. System starts the event |
| **Result** | Actor successfully creates a new event |
| **Exception** | 1. There are already more than 5 on-going events |

---

## Test Scenario: **Start Event**

| **Name**                     | Start Event                                                                                     |
|------------------------------|-------------------------------------------------------------------------------------------------|
| **Actor**                    | User                                                                                            |
| **Description**              | Actor starts an event.                                                                          |
| **Pre-condition**            | Actor has successfully created an account and is logged into the app.                           |
| **Scenario**                 | 1. Actor chooses to create a new event.<br> 2. System asks for the name of the event, date, and location.<br>3. Actor enters required information ->Name: "Meeting at the mall," Date: 28/08/2025, Time: 17:30, Location: SuperMall Venlo.<br> 4. System asks the actor to confirm event creation. <br>5. Actor confirms entered information.                                                          |
| **Result**                   | Actor successfully creates the event.                                                           |
| **Exception**                | 1. If the date inserted by the actor is before the current day, the system returns to step 2 and displays an error message. |
