# OT zones and conduits (ot/model.yaml), Kestrel's own rules. The words are
# ISA/IEC 62443's: zone, conduit, target (SL-T) and achieved (SL-A) level.
# Each rule names the published principle it serves (ASD's ACSC + partners,
# Oct 2024; NCSC secure connectivity principles for OT, Jan 2026).
package kestrel.ot

zones := input.zones

conduits := object.get(input, "conduits", [])

kind(z) := object.get(zones, [z, "kind"], "undeclared")

# OT01 a conduit joins two declared, different zones.
deny contains msg if {
	some c in conduits
	some z in [c.from, c.to]
	not zones[z]
	msg := sprintf("OT01 %s names zone %s, which is not declared", [c.id, z])
}

deny contains msg if {
	some c in conduits
	c.from == c.to
	msg := sprintf("OT01 %s joins %s to itself", [c.id, c.from])
}

# OT02 an enterprise zone never shares a conduit with a control or safety
# zone: every path goes through the boundary (harden your OT boundary).
deny contains msg if {
	some c in conduits
	kinds := {kind(c.from), kind(c.to)}
	"enterprise" in kinds
	count(kinds & {"control", "safety"}) > 0
	msg := sprintf("OT02 %s joins %s straight to %s", [c.id, c.from, c.to])
}

# OT03 a conduit to a control zone is opened from the control side
# (limit the exposure of your connectivity).
deny contains msg if {
	some c in conduits
	some z in [c.from, c.to]
	kind(z) == "control"
	object.get(c, "opened_by", "nobody") != z
	msg := sprintf("OT03 %s is opened by %s, not by %s", [c.id, object.get(c, "opened_by", "nobody"), z])
}

# OT04 the safety system has no conduit at all (safety is paramount).
deny contains msg if {
	some c in conduits
	some z in [c.from, c.to]
	kind(z) == "safety"
	msg := sprintf("OT04 %s touches the safety zone %s", [c.id, z])
}

# OT05 every conduit is logged and owned (all connectivity logged and monitored).
deny contains msg if {
	some c in conduits
	object.get(c, "logged", false) != true
	msg := sprintf("OT05 %s is not logged", [c.id])
}

deny contains msg if {
	some c in conduits
	not c.owner
	msg := sprintf("OT05 %s has no owner", [c.id])
}

# OT06 a conduit into the OT side names who can cut it (establish an isolation plan).
deny contains msg if {
	some c in conduits
	some z in [c.from, c.to]
	kind(z) in {"boundary", "control"}
	not c.isolate
	msg := sprintf("OT06 %s names nobody who can isolate it", [c.id])
}

# OT07 a zone below its target level carries an owned gap that has not expired.
deny contains msg if {
	some id, z in zones
	z.sl_achieved < z.sl_target
	not gap_open(z)
	msg := sprintf("OT07 %s achieves SL %d, target %d, no open gap", [id, z.sl_achieved, z.sl_target])
}

gap_open(z) if {
	z.gap.owner
	time.parse_ns("2006-01-02", z.gap.until) > time.now_ns()
}
