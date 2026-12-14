[← Project overview](../README.md) · [Implementation](implementation.md) · [Security and rollback](security-considerations.md)

# Troubleshooting guide

A synchronization gap left files on the old share. People could keep editing a copy that other users couldn't see. Giving everyone broader rights would have left that data problem untouched.

| Symptom | How I would isolate it | Validation |
|---|---|---|
| Browse succeeds but save fails | The share accepted the session. Check effective Modify rights at the exact folder and whether the application needs create and rename. | Create, edit and rename a disposable file as the intended user. |
| New member still denied | Check the user's current session and role scope. A Group Policy refresh alone does not prove new group claims are present. | Retest from a fresh session and compare with a negative control. |
| PIN sign-in fails intermittently | Password sign-in restored access in my case. That observation alone cannot identify the reason. Capture ticket and network state before changing sessions. | Compare the next PIN session and keep the case open if the issue returns. |
| Two files have the same size | A count or size check misses edits. Compare digests from consistent snapshots. | Ask the content owner which revision is authoritative. |

## Reproduce the decision

![Annotated synthetic output](../screenshots/lab-results.png)

The child-folder case passes the network, ticket and share checks. The next investigation belongs at the folder. The retest shows the expected result in the lab.

[Inspect the captured rows](../examples/observed.json) · [Open the test cases](../tests/Project.Tests.ps1)

## Historical boundary

Group-based access started working and I recovered requested files. The password sign-in workaround was temporary. I would keep the old share available for recovery until full reconciliation and owner acceptance. Final retirement of that share is unconfirmed.
