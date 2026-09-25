Kestrel Freight (fictional) - risk heat table, GENERATED - do not edit.
From risk/register.yaml 1.0.0 and risk/appetite.yaml 1.0.0.
! = outside the board's appetite

| impact \ likelihood | very-low  | low       | moderate  | high      | very-high |
|---------------------|-----------|-----------|-----------|-----------|-----------|
| very-high           |           | ! R04 R07 | !         | !         | !         |
| high                |           | R02 R05   | ! R01 R06 | !         | !         |
| moderate            |           | R08       |           | ! R03     | !         |
| low                 |           |           |           |           | !         |
| very-low            |           |           |           |           |           |

Outside appetite - treated, never accepted by us:
  R01  moderate x high      mitigate C08
  R03  high x moderate      mitigate C07
  R04  low x very-high      mitigate C01 C04
  R06  moderate x high      mitigate C06
  R07  low x very-high      mitigate planned: Section 18
