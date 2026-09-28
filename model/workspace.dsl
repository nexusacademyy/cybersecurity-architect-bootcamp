workspace "Kestrel Freight" "FICTIONAL company, invented for this course." {
    !identifiers hierarchical

    model {
        customer = person "Business Customer" "Books and tracks shipments."
        driver = person "Driver" "Delivers loads with a company phone."
        dispatcher = person "Dispatcher" "Plans routes in the office."

        platform = softwareSystem "Shipment Platform" "Bookings, tracking, dispatch." {
            !docs docs
            !adrs ../decisions madr
            group "Company phones" {
                app = container "Driver App" "Jobs and proof of delivery." "Mobile app"
            }
            group "Internet-facing zone" {
                bff = container "Customer BFF" "New customer platform: pages and session; tokens stay server side." "Web app"
                apigw = container "API Gateway" "Checks tokens, size and rate on every call." "Envoy"
                api = container "Shipment API" "Bookings and tracking for customers." "HTTPS JSON"
                gateway = container "Driver Gateway" "Serves the driver app." "HTTPS JSON"
                egress = container "Egress Proxy" "Lets out only named partner endpoints." "Envoy"
            }
            group "Internal zone" {
                dispatch = container "Dispatch Service" "Jobs, routes, tracking status." "Service"
                queue = container "Event Queue" "Booking and delivery events." "Message broker" "Queue"
                db = container "Shipment Database" "Shipments, proof of delivery." "SQL database" "Database"
                exchange = container "Partner Exchange" "Talks to partners and depots." "Service"
                assistant = container "Assistant Gateway" "The only way to the model; one session, one account." "Service"
                llm = container "Language Model" "Local model file, pinned; no route out." "Model server"
                tools = container "Tool Policy" "Decides every proposed tool call; default deny." "OPA"
            }
        }
        wms = softwareSystem "Depot Warehouse System" "Legacy, on premises at each depot." "Legacy"
        carriers = softwareSystem "Partner Carrier Systems" "Run subcontracted legs." "External"
        brokers = softwareSystem "Customs Broker Systems" "Clear cross-border loads." "External"
        payments = softwareSystem "Payment Provider" "Takes card payments." "External"
        otb = softwareSystem "Depot OT Boundary" "The sorting line's only door. No path from the platform." "OT"

        customer -> platform.bff "Books and tracks shipments" "HTTPS" {
            tags "Crosses trust boundary"
            properties {
                "authn" "Customer login, OIDC; session cookie"
            }
        }
        driver -> platform.app "Records jobs and proof of delivery" "Touch screen" {
            tags "Crosses trust boundary"
            properties {
                "authn" "Phone PIN, driver login"
            }
        }
        dispatcher -> platform.dispatch "Assigns jobs and routes" "HTTPS" {
            tags "Crosses trust boundary"
            properties {
                "authn" "Staff single sign-on"
            }
        }
        platform.bff -> platform.apigw "Calls" "HTTPS"
        platform.apigw -> platform.api "Forwards checked calls" "HTTPS"
        platform.bff -> platform.assistant "Asks the support assistant" "HTTPS" {
            tags "Crosses trust boundary"
            properties {
                "authn" "Customer session as the key"
            }
        }
        platform.assistant -> platform.llm "Sends the question" "HTTP"
        platform.assistant -> platform.tools "Asks about each tool call" "HTTP"
        platform.assistant -> platform.dispatch "Reads the caller's shipment status" "HTTPS"
        platform.bff -> payments "Redirects customer to pay; no card data" "HTTPS" {
            tags "Crosses trust boundary,Crosses organisation"
            properties {
                "authn" "Signed merchant redirect"
            }
        }
        platform.app -> platform.gateway "Syncs jobs and proof of delivery" "HTTPS" {
            tags "Crosses trust boundary"
            properties {
                "authn" "Driver token, device certificate"
            }
        }
        platform.api -> platform.queue "Publishes booking events" "AMQP" {
            tags "Crosses trust boundary"
            properties {
                "authn" "mTLS service identity"
            }
        }
        platform.api -> platform.dispatch "Reads tracking status" "HTTPS" {
            tags "Crosses trust boundary"
            properties {
                "authn" "mTLS service identity"
            }
        }
        platform.gateway -> platform.queue "Publishes delivery events" "AMQP" {
            tags "Crosses trust boundary"
            properties {
                "authn" "mTLS service identity"
            }
        }
        platform.dispatch -> platform.queue "Consumes events" "AMQP"
        platform.dispatch -> platform.db "Reads and writes" "SQL"
        platform.dispatch -> platform.exchange "Hands over legs and status" "HTTPS"
        platform.exchange -> platform.egress "Calls partners and depots through" "HTTP proxy" {
            tags "Crosses trust boundary"
            properties {
                "authn" "mTLS service identity"
            }
        }
        platform.egress -> carriers "Hands over legs: names, addresses" "HTTPS API" {
            tags "Crosses trust boundary,Crosses organisation"
            properties {
                "authn" "mTLS, one certificate per partner"
            }
        }
        platform.egress -> brokers "Sends customs documents" "HTTPS API" {
            tags "Crosses trust boundary,Crosses organisation"
            properties {
                "authn" "mTLS, one certificate per broker"
            }
        }
        platform.egress -> wms "Exchanges consignment status" "SFTP file drop, nightly" {
            tags "Crosses trust boundary"
            properties {
                "authn" "SSH key per depot"
            }
        }

        wms -> otb "Hands the sort plan to" "Conduit K02, depot only"

        !include deployment.dsl
    }

    views {
        systemContext platform "Context" "Kestrel (fictional): context." {
            include *
            autoLayout lr
        }
        container platform "Containers" "Kestrel (fictional): trust zones." {
            include *
            autoLayout lr
        }
        systemLandscape "Depot" "Kestrel (fictional): the depot. No line from the platform to the OT boundary." {
            include wms otb
            autoLayout lr
        }
        deployment platform "Production" "Deployment" "Kestrel (fictional): where it runs." {
            include *
            autoLayout lr
        }
        styles {
            element "Element" {
                background #f4f1ea
                color #2b2f36
                stroke #2b2f36
            }
            element "Person" {
                shape person
            }
            element "External" {
                border dashed
            }
            element "OT" {
                border dashed
                stroke #c8553d
            }
            element "Queue" {
                shape pipe
            }
            element "Database" {
                shape cylinder
            }
            element "Group" {
                color #2b2f36
                stroke #c8553d
            }
            relationship "Crosses organisation" {
                color #c8553d
                thickness 3
            }
            relationship "Crosses trust boundary" {
                color #c8553d
                thickness 3
            }
        }
    }
    configuration {
        scope softwaresystem
    }
}
