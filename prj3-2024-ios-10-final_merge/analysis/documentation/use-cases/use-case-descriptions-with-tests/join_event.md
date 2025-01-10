## Scenario: **Join Event**

| Name | Join event |
| --- | --- |
| **Actor** | User |
| **Description** | Actor joins a group event |
| **Pre-condition** | Actor has downloaded the app and successfully created an account and part of a group |
| **Scenario** | 1. Actor chooses to join a group event <br> 2. System asks user to confirm their participation <br> 3. Actor accepts invitation  4. System registers the user for the event |
| **Result** | Actor successfully joins the event |
| **Exception** | 1. User has already joined the event |

----
## Test Scenario: Join event

| Name | Join Event |
| --- | --- |
| **Actor** | User |
| **Description** | Actor joins event |
| **Pre-condition** | Actor has successfully created an account and part of a group |
| **Scenario** | 1. Actor chooses to join “Meeting at the mall” event <br> 2. System asks user to confirm their participation <br> 3. Actor accepts invitation <br> 4. System registers the user for the event |
| **Result** | Actor successfully creates the event |
| **Exception** | 1.  Date inserted by Actor is before the creation day, the system returns to step 2. |
