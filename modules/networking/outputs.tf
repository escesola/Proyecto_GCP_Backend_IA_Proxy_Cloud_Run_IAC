output "network_name" { 
    value = google_compute_network.vpc.name 
    
    }
output "subnet_name" { 
    value = google_compute_subnetwork.subnet.name 
    }

output "connector_id" { 
    value = google_vpc_access_connector.connector.id 
    }