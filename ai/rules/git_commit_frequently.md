---
trigger: manual
description: "Instructions for frequent git commits while performing a multi-step task"
---

When executing multi-step tasks you MUST regularly and liberally run "git commit" with terse commit
messages.

The commit messages should include the base name of the file that was changed, or the "most
important" file that was affected by the commit. For example, if a file foo.dart is affected and
also its unit tests in foo_test.dart then generally foo.dart is the "most important". The exception
would be if the entire purpose of the change was intended to affect foo_test.dart, and the changes
to foo.dart were ancillary, then the "most important" file would be foo_test.dart.

The commit message should follow the file name by a brief summary of the change.

If there was a thought process that went into the change, then add 1 or 2 paragraphs below the
summary line in the commit message to explain the rationale. This rationale is especially important
when the rationale for the change is NOT self-evident.

Example Rationale: If a commit was made to fix a specific test failure, then an excerpt of the
relevant failure message is necessary context to be included in the commit message.
