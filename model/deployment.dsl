production = deploymentEnvironment "Production" {
    deploymentNode "Company phones" "Enrolled in device management." "Managed phone" {
        properties {
            "zone" "Company phones"
        }
        containerInstance platform.app
    }
    deploymentNode "Container platform" "Kestrel's hosting." "Containers" {
        deploymentNode "Edge network" "Reachable from the internet." "sa-edge" {
            properties {
                "zone" "Internet-facing zone"
                "network" "sa-edge"
            }
            containerInstance platform.portal
            containerInstance platform.api
            containerInstance platform.gateway
            containerInstance platform.egress
        }
        deploymentNode "Private network" "No route to the internet." "sa-private" {
            properties {
                "zone" "Internal zone"
                "network" "sa-private"
            }
            containerInstance platform.dispatch
            containerInstance platform.queue
            containerInstance platform.db
            containerInstance platform.exchange
        }
    }
}
