workspace "Kestrel Freight" "FICTIONAL company, invented for this course." {
    !identifiers hierarchical

    model {
        customer = person "Business Customer" "Books and tracks shipments."
        driver = person "Driver" "Delivers loads with a company phone."
        dispatcher = person "Dispatcher" "Plans routes in the office."

        platform = softwareSystem "Shipment Platform" "Bookings, tracking, dispatch."
        wms = softwareSystem "Depot Warehouse System" "Legacy, on premises at each depot." "Legacy"
        carriers = softwareSystem "Partner Carrier Systems" "Run subcontracted legs." "External"
        brokers = softwareSystem "Customs Broker Systems" "Clear cross-border loads." "External"
        payments = softwareSystem "Payment Provider" "Takes card payments." "External"

        customer -> platform "Books and tracks shipments" "HTTPS"
        driver -> platform "Gets jobs, records proof of delivery" "HTTPS"
        dispatcher -> platform "Assigns jobs and routes" "HTTPS"
        platform -> wms "Exchanges consignment status" "SFTP file drop"
        platform -> carriers "Hands over legs: names, addresses" "HTTPS API" "Crosses organisation"
        platform -> brokers "Sends customs documents" "HTTPS API" "Crosses organisation"
        platform -> payments "Redirects customer to pay; no card data" "HTTPS" "Crosses organisation"
    }

    views {
        systemContext platform "Context" "Kestrel (fictional): context." {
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
            relationship "Crosses organisation" {
                color #c8553d
                thickness 3
            }
        }
    }
    configuration {
        scope softwaresystem
    }
}
