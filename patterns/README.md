# patterns

Kestrel Freight's security pattern catalogue (fictional company).
Our own wording. The Open Security Architecture library is linked,
not copied: https://www.opensecurityarchitecture.org (CC BY-SA 4.0).

Every entry is a file `Pnn-name.md` with these fields:

    id, name, status, problem, solution
    where      containers in model/workspace.dsl
    controls   ids in controls/register.yaml
    decisions  ADR files in decisions/, which must link back
    revisit    for planned and proposed: when we decide

status is one of:
    in-use     in the model; needs an ACCEPTED decision record
    proposed   needs a proposed or accepted decision record
    planned    not designed yet; says when we revisit it
    not-used   says why

Checked by `checks/patterns.py`.
