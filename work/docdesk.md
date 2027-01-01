# docdesk

> Reads invoices and receipts, says how sure it is of each field, and checks the sums. Runs on your computer.

- Built by: [Ritesh Dhekane](https://ritesh-dhekane.github.io/)
- Status: Open source
- Role: Solo developer
- Built with: Python, pypdf, MCP
- Type: AI, Open source

- [Project page](https://ritesh-dhekane.github.io/work/docdesk)
- [Source code](https://github.com/Ritesh-Dhekane/docdesk)

Problem: Typing invoices by hand is slow, and tools that guess silently are worse.

## The problem

Copying figures from invoices is slow. Software that reads them often guesses, and does not say when it is guessing.

## What I built

- **Reading:** type, supplier, number, dates, tax, totals and line items from PDFs with text, or plain text files.
- **Checking:** every field shows how sure the program is and where on the page it was found. Sums are checked.
- **Review list:** anything unsure or not adding up waits for a person.
- **Questions:** totals come from the saved fields with exact sums, and answers name the file and page.
- **MCP server:** AI assistants can read the documents but not change them.

## How well it works

- All fields were right on 10 held-out sample documents, but those came from the same generator as the samples I built with.
- On ten fresh documents with layouts from India, the UK, the US and Europe, it read 35 of 66 fields. It was never sure
  and wrong, and unsure fields go to the review list. One fix was made after seeing these documents.

## Good to know

Scanned images are not supported. The code is public under the MIT licence, and nothing leaves your computer.
