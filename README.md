# ProjectTaskOutbound

A small AL extension for Microsoft Dynamics 365 Business Central that makes outbound HTTP calls from a project task and handles the JSON that goes in and comes back.

The external service is [JSONPlaceholder](https://jsonplaceholder.typicode.com), a free fake REST API. It's handy for practicing `HttpClient` because you don't need an account or a key. It also doesn't save anything you send it.

## What it does

The extension adds an "External Sync" group and two actions to the Project Task Card.

"Fetch from Service" calls `GET /todos/{External Todo Id}`. It stores the returned title along with the sync time and status. If the todo is marked completed, it also completes the task through the `Project Task Mgt.` codeunit.

"Send Completion" calls `POST /posts` with the task number and a "Completed in Business Central on ..." note, then saves the returned `id` as the outbound reference number. The action doesn't check whether the task is actually completed.

Both calls time out after 10 seconds.

There is also a codeunit, `Project Task Sync Job` (50253), that runs the fetch for every task with an External Todo Id. You can schedule it with a job queue entry. It has no per-task error handling, so one failed call stops the run.

## Objects

| Type | ID | Name |
| --- | --- | --- |
| Table extension | 50250 | Project Task Outbound Ext |
| Codeunit | 50251 | Project Task Outbound |
| Page extension | 50252 | Project Task Card Outbound |
| Codeunit | 50253 | Project Task Sync Job |

The table extension adds these fields to `Project Task`:

| Field | Type | Editable |
| --- | --- | --- |
| External Todo Id | Integer | Yes |
| External Title | Text[250] | No |
| Last Sync At | DateTime | No |
| Last Sync Status | Text[100] | No |
| Outbound Ref No. | Integer | No |

## Requirements

- Business Central 28.0 or later (AL runtime 17.0)
- Visual Studio Code with the AL Language extension
- The `Example` extension (publisher Albert Assaad, version 1.0.0.0). It provides the `Project Task` table, the `Project Task Card` page and the `Project Task Mgt.` codeunit. This repository doesn't include it, so this project won't compile without it.

## Setup

1. Clone the repository and open the folder in VS Code.

   ```sh
   git clone https://github.com/AlbertAssaad/ProjectTaskOutbound.git
   ```

2. Publish the `Example` extension to your environment.
3. Edit `.vscode/launch.json` so it points to your sandbox or server.
4. Run `AL: Download Symbols`.
5. Press F5 to build and publish.
6. In Business Central, open Extension Management, click ProjectTaskOutbound and turn on "Allow HttpClient Requests". Sandboxes usually have this off, and the calls will fail until you enable it.

## Try it

1. Open a project task card.
2. Enter a number in External Todo Id. JSONPlaceholder has todos 1 through 200.
3. Choose "Fetch from Service". The External Title and sync fields should fill in.
4. Choose "Send Completion". Outbound Ref No. will normally be 101, because JSONPlaceholder pretends to create a new post each time.

To use a different service, change `ServiceBaseUrlTok` in `Cod50251.ProjectTaskOutbound.al`. You'll probably need to adjust the JSON field names too.
