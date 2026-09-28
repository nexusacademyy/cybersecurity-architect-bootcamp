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
            containerInstance platform.bff
            containerInstance platform.apigw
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
            containerInstance platform.assistant
            containerInstance platform.tools
            deploymentNode "Model network" "Only the assistant gateway and tool policy reach it." "sa-ai-net" {
                properties {
                    "zone" "Internal zone"
                    "network" "sa-ai-net"
                }
                containerInstance platform.llm
            }
        }
    }
}
