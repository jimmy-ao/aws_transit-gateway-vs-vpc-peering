# aws_transit-gateway-vs-vpc-peering

Companion lab for a three-part series on connecting VPCs on AWS:

1. **VPC Peering: Two VPCs, One Handshake** — `peering/`
2. **Transit Gateway: The VPC Roundabout** — `tgw/`
3. **Transit Gateway vs Peering: Mind the MTU** — `mtu-lab/`

All stacks share `modules/lab-vpc`: a private-only VPC (no IGW, no NAT) with one subnet and one test instance running a tiny HTTP server on port 8080.

## Architecture

### Peering stack (`peering/`)

![VPC peering lab architecture](docs/peering-architecture.png)

### Transit Gateway stack (`tgw/`)

![Transit Gateway lab architecture](docs/tgw-architecture.png)

Same three VPCs and CIDRs, one attachment each to a Transit Gateway. Default route table association and propagation are off. B (shared) reads the `shared` route table, which knows A and C. A and C (spokes) read the `spokes` route table, which knows B, and each other unless `isolate_spokes = true`.

### MTU lab (`mtu-lab/`)

![MTU lab architecture](docs/mtu-lab-architecture.png)

One client (A), two paths: B over VPC peering (MTU 9001) and C over a Transit Gateway (MTU 8500). `allow_pmtud` adds the security group rule for ICMP "fragmentation needed" (type 3, code 4), so you can compare a silent black hole with working Path MTU Discovery.

## Naming and tags

Resources are named `<env>-<type>-<region>-<descriptor>`, for example `l-pcx-eun1-a-b` or `l-ec2-eun1-b-test` with the defaults (`lab` → `l`, `eu-north-1` → `eun1`; codes live in each stack's `locals.tf`).

The provider adds `Project`, `Region` and `Environment` to everything. On top of that, every resource carries:

- `Service`: the AWS resource type, such as `vpc`, `vpcPeeringConnection`, `transitGateway`, `transitGatewayVpcAttachment`, `transitGatewayRouteTable` or `securityGroupRule`
- `Purpose`: the part of the lab it belongs to: `vpcPeering` (VPCs A and B, `pcx-a-b`), `transitivityDemo` (VPC C, `pcx-b-c`) or `transitGateway` (everything in `tgw/`)

To split the bill in Cost Explorer, activate `Purpose` as a cost allocation tag in the Billing console first.

## Files (peering stack)

| File | What it creates |
| --- | --- |
| `peering/versions.tf` | Terraform and provider version constraints |
| `peering/providers.tf` | AWS provider and default tags: `Project`, `Region`, `Environment` |
| `peering/variables.tf` | `region` (`eu-north-1`), `environment` (`lab`), `project` (`tgw-vs-peering`), `az_id`, `instance_type`, `transitivity_demo` |
| `peering/locals.tf` | Short environment and region codes used in names, and the VPC CIDRs |
| `peering/main.tf` | VPCs A, B, C (via the module) |
| `peering/vpc-peering.tf` | Both peering connections and their routes |
| `peering/outputs.tf` | Instance IDs and IPs, peering ID, endpoint ID |
## Files (Transit Gateway stack)

| File | What it creates |
| --- | --- |
| `tgw/versions.tf`, `tgw/providers.tf`, `tgw/locals.tf` | Same as the peering stack |
| `tgw/variables.tf` | Same as the peering stack, plus `isolate_spokes` (default `false`) |
| `tgw/main.tf` | VPCs A, B, C (via the module) |
| `tgw/transit-gateway.tf` | Transit Gateway, one `/28` attachment subnet and one attachment per VPC, `10.0.0.0/8 → tgw` route in each VPC |
| `tgw/tgw-route-tables.tf` | `shared` and `spokes` route tables, associations and propagations |
| `tgw/outputs.tf` | Instance IDs and IPs, Transit Gateway and route table IDs, endpoint ID |

## Files (MTU lab)

| File | What it creates |
| --- | --- |
| `mtu-lab/versions.tf`, `mtu-lab/providers.tf`, `mtu-lab/locals.tf` | Same as the other stacks |
| `mtu-lab/variables.tf` | Same as the other stacks, plus `allow_pmtud` (default `false`) and `test_file_mb` (default `50`) |
| `mtu-lab/main.tf` | VPCs A, B, C (via the module), `Purpose = mtuLab` |
| `mtu-lab/vpc-peering.tf` | Path 1: A ↔ B peering and its routes |
| `mtu-lab/transit-gateway.tf` | Path 2: Transit Gateway, `/28` subnets and attachments for A and C, one route table, VPC routes |
| `mtu-lab/outputs.tf` | Instance A ID, B and C IPs |

## Shared module

| Path | What it creates |
| --- | --- |
| `modules/lab-vpc/` | One private VPC: subnet, route table, security groups, test instance, optional Instance Connect Endpoint, optional PMTUD rule (`allow_pmtud`) and test file (`test_file_mb`) |

## Quick start (peering)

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

## Quick start (Transit Gateway)

```bash
cd tgw
terraform init
terraform apply
```

Connect to A the same way, then:

```bash
curl http://<instance_b_ip>:8080                # Hello from vpc-b
curl --max-time 5 http://<instance_c_ip>:8080   # Hello from vpc-c: the hub does transit
```

Segmentation demo:

```bash
terraform apply -var isolate_spokes=true        # A and C can reach B, not each other
```

## Quick start (MTU lab)

```bash
cd mtu-lab
terraform init
terraform apply                       # round 1: PMTUD blocked
```

Connect to A the same way, then:

```bash
ping -M do -s 8973 -c 3 <ip_b_via_peering>   # OK: 9001 bytes over peering
ping -M do -s 8973 -c 3 <ip_c_via_tgw>       # 100% loss, silently
ping -M do -s 8472 -c 3 <ip_c_via_tgw>       # OK: 8500 bytes fits the hub
curl -o /dev/null http://<ip_c_via_tgw>:8080/big.bin   # OK: TCP MSS is clamped
```

Round 2:

```bash
terraform apply -var allow_pmtud=true
ping -M do -s 8973 -c 3 <ip_c_via_tgw>       # Frag needed and DF set (mtu = 8500)
ip route get <ip_c_via_tgw>                  # cached mtu 8500
```

## Cost

- VPC peering: no hourly charge. Data within one AZ is free; all subnets use the same AZ ID (`eun1-az1` by default).
- EC2 Instance Connect Endpoint: no charge.
- Three `t3.micro` instances: the only real cost of the peering stack. Set `transitivity_demo = false` to run two.
- Transit Gateway: billed per attachment-hour (three attachments here) plus per GB processed. In US East that's $0.05 per attachment-hour and $0.02 per GB; check your Region on the [pricing page](https://aws.amazon.com/transit-gateway/pricing/). Destroy the `tgw/` stack when you're done.

## Cleanup

In each stack you deployed:

```bash
terraform destroy
```

## License

MIT
