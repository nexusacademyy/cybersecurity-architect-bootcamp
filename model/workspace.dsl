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
                portal = container "Customer Portal" "Booking and tracking pages." "Web app"
                api = container "Shipment API" "Bookings and tracking for customers." "HTTPS JSON"
                gateway = container "Driver Gateway" "Serves the driver app." "HTTPS JSON"
                egress = container "Egress Proxy" "Lets out only named partner endpoints." "Envoy"
            }
            group "Internal zone" {
                dispatch = container "Dispatch Service" "Jobs, routes, tracking status." "Service"
                queue = container "Event Queue" "Booking and delivery events." "Message broker" "Queue"
                db = container "Shipment Database" "Shipments, proof of delivery." "SQL database" "Database"
                exchange = container "Partner Exchange" "Talks to partners and depots." "Service"
            }
        }
        wms = softwareSystem "Depot Warehouse System" "Legacy, on premises at each depot." "Legacy"
        carriers = softwareSystem "Partner Carrier Systems" "Run subcontracted legs." "External"
        brokers = softwareSystem "Customs Broker Systems" "Clear cross-border loads." "External"
        payments = softwareSystem "Payment Provider" "Takes card payments." "External"

        customer -> platform.portal "Books and tracks shipments" "HTTPS" {
            tags "Crosses trust boundary"
            properties {
                "authn" "Customer login, OIDC"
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
        platform.portal -> platform.api "Calls" "HTTPS"
        platform.portal -> payments "Redirects customer to pay; no card data" "HTTPS" {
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
