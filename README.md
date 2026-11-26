# aws_transit-gateway-vs-vpc-peering

Companion lab for a three-part series on connecting VPCs on AWS:

1. **VPC Peering: Two VPCs, One Handshake** — `peering/`
2. **Transit Gateway: The VPC Roundabout** — `tgw/` (coming soon)
3. **Transit Gateway vs Peering: Mind the MTU** — `mtu-lab/` (coming soon)

All stacks share `modules/lab-vpc`: a private-only VPC (no IGW, no NAT) with one subnet and one test instance running a tiny HTTP server on port 8080.

## Architecture (peering stack)

![VPC peering lab architecture](docs/peering-architecture.png)

## Naming and tags

Resources are named `<env>-<type>-<region>-<descriptor>`, for example `l-pcx-eun1-a-b` or `l-ec2-eun1-b-test` with the defaults (`lab` → `l`, `eu-north-1` → `eun1`; codes live in `peering/locals.tf`).

The provider adds `Project`, `Region` and `Environment` to everything. On top of that, every resource carries:

- `Service`: the AWS resource type, such as `vpc`, `vpcPeeringConnection`, `instanceConnectEndpoint` or `securityGroupRule`
- `Purpose`: the part of the lab it belongs to, `vpcPeering` (VPCs A and B, `pcx-a-b`) or `transitivityDemo` (VPC C, `pcx-b-c`)

To split the bill in Cost Explorer, activate `Purpose` as a cost allocation tag in the Billing console first.

## Files (peering stack)

| File | What it creates |
| --- | --- |
| `peering/versions.tf` | Terraform and provider version constraints |
| `peering/providers.tf` | AWS provider and default tags: `Project`, `Region`, `Environment` |
| `peering/variables.tf` | `region` (`eu-north-1`), `environment` (`lab`), `project` (`tgw-vs-peering`), `az_id`, `instance_type`, `transitivity_demo` |
| `peering/locals.tf` | Short environment and region codes used in names, and the VPC CIDRs |
| `peering/main.tf` | VPCs A, B, C (via the module), both peering connections and their routes |
| `peering/outputs.tf` | Instance IDs and IPs, peering ID, endpoint ID |
| `modules/lab-vpc/` | One private VPC: subnet, route table, security groups, test instance, optional Instance Connect Endpoint |

## Quick start

```bash
cd peering
terraform init
terraform apply
```

Connect to the instance in VPC A through the EC2 Instance Connect Endpoint:

```bash
aws ec2-instance-connect ssh \
  --instance-id "$(terraform output -raw instance_a_id)" \
  --connection-type eice
```

From there:

```bash
curl http://<instance_b_ip>:8080   # Hello from vpc-b
curl --max-time 5 http://<instance_c_ip>:8080   # times out: peering is not transitive
```

## Cost

- VPC peering: no hourly charge. Data within one AZ is free; all subnets use the same AZ ID (`eun1-az1` by default).
- EC2 Instance Connect Endpoint: no charge.
- Three `t3.micro` instances: the only real cost. Set `transitivity_demo = false` to run two.

## Cleanup

```bash
terraform destroy
```

## License

MIT
