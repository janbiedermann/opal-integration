# Vendored IRB

The original Opal import identifies ruby/irb master at
[`09ba7202c49b81dc7ebe774a7b7e50bf3950a162`](https://github.com/ruby/irb/tree/09ba7202c49b81dc7ebe774a7b7e50bf3950a162).
It reports version 1.18.0 but is newer than the v1.18.0 tag
`31e068afc4551a2ade0af172455a396e675117b8`; the tag is not the import's
source. The pinned archive is SHA-256 verified and cached by 0354. The upstream
`LICENSE.txt` is retained here verbatim. It is not added to the Opal tree,
because the original import did not include it and the reconstructed tree
must remain identical.

03545 removes the five upstream files omitted by the original port; 03547
contains the Opal adaptations and the separately attributed help-line fix;
03548 retains the original lint integration. Tests for the IRB executable
enter later with its own patch, not with the original import.
