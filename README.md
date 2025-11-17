# Hospital Pharmacy Investigational Drug Service

A blockchain-based clinical trials platform for managing research medications, coordinating dispensing, and maintaining accountability throughout the investigational drug lifecycle.

## Overview

This smart contract system provides a comprehensive solution for hospital pharmacy investigational drug services, ensuring proper management of research medications in clinical trials. The platform maintains complete chain-of-custody documentation, coordinates protocol-compliant dispensing, and ensures regulatory accountability for investigational products.

## Features

### Core Functionality
- **Drug Inventory Management**: Track investigational drug lot numbers, expiration dates, and quantities
- **Protocol Coordination**: Link medications to specific research protocols and IRB approvals
- **Dispensing Control**: Record medication distribution to study participants with visit tracking
- **Accountability Records**: Maintain complete chain of custody for all investigational products
- **Temperature Monitoring**: Document storage condition compliance
- **Return/Destruction Tracking**: Log returned medications and destruction procedures

### Key Capabilities
- Real-time inventory monitoring for all investigational products
- Protocol-specific dispensing authorization
- Automated expiration date alerts
- Complete audit trail for regulatory inspections
- Multi-site coordination support
- Adverse event medication reconciliation

## Technical Architecture

### Smart Contract Components

**investigational-drug-coordinator**
- Manages drug registration and inventory
- Controls protocol enrollment and authorization
- Tracks dispensing activities and patient assignments
- Maintains accountability records
- Documents storage and handling compliance
- Coordinates returns and destructions

## Regulatory Compliance

### FDA/ICH-GCP Requirements
- **21 CFR Part 312**: Investigational New Drug (IND) regulations
- **ICH-GCP Guidelines**: Good Clinical Practice compliance
- **Chain of Custody**: Complete documentation from receipt to final disposition
- **Accountability Records**: Detailed tracking for all investigational products
- **Storage Requirements**: Temperature and condition monitoring
- **Audit Readiness**: Comprehensive records for regulatory inspections

## Use Cases

1. **Hospital Pharmacies**: Manage investigational drug services for clinical trial sites
2. **Research Coordinators**: Track medication dispensing for study participants
3. **Principal Investigators**: Verify protocol compliance and drug accountability
4. **Regulatory Auditors**: Access complete chain-of-custody documentation
5. **Sponsors**: Monitor investigational product distribution across sites
6. **IRB/Ethics Committees**: Review drug management procedures

## Data Structures

### Drug Record
- Unique drug identifier
- Protocol number and IRB approval
- Lot number and expiration date
- Current inventory quantity
- Storage requirements
- Dispensing restrictions

### Dispensing Record
- Patient/subject identifier
- Visit number and date
- Quantity dispensed
- Dispensing pharmacist
- Protocol compliance verification
- Return documentation

### Accountability Log
- Receipt documentation
- Storage condition monitoring
- Dispensing activities
- Return processing
- Destruction records
- Audit trail entries

## Security Features

- **Access Control**: Role-based permissions for pharmacists, coordinators, and investigators
- **Data Integrity**: Blockchain immutability ensures tamper-proof records
- **Audit Trail**: Complete history of all drug movements and transactions
- **Protocol Authorization**: Dispensing limited to approved protocols only
- **Patient Privacy**: De-identified participant tracking for HIPAA compliance

## Getting Started

### Prerequisites
- Clarinet installed
- Stacks blockchain node access
- Understanding of clinical trial regulations
- Hospital IRB approval for investigational protocols

### Installation
```bash
# Clone the repository
git clone https://github.com/[username]/Hospital-pharmacy-investigational-drug-service.git

# Navigate to project directory
cd Hospital-pharmacy-investigational-drug-service

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

## Contract Deployment

1. Review and configure `Clarinet.toml`
2. Test on devnet: `clarinet integrate`
3. Deploy to testnet for validation
4. Production deployment after IRB and regulatory review

## Integration

The smart contract can be integrated with:
- Electronic Data Capture (EDC) systems
- Clinical Trial Management Systems (CTMS)
- Hospital pharmacy information systems
- Temperature monitoring devices
- IRB management platforms
- Sponsor drug accountability systems

## Benefits

- **Regulatory Compliance**: Automated documentation meets FDA/ICH-GCP requirements
- **Operational Efficiency**: Streamlined dispensing and accountability processes
- **Audit Readiness**: Complete, immutable records always available for inspection
- **Patient Safety**: Ensures only authorized medications dispensed per protocol
- **Cost Reduction**: Minimizes drug wastage through proper inventory management
- **Multi-Site Coordination**: Centralized tracking across research locations

## Workflow

1. **Drug Receipt**: Log investigational products upon delivery with lot verification
2. **Protocol Setup**: Link drugs to approved protocols and authorized personnel
3. **Dispensing**: Record medication distribution to study participants
4. **Monitoring**: Track storage conditions and expiration dates
5. **Returns**: Document returned medications and reasons
6. **Destruction**: Log final disposition of investigational products
7. **Reconciliation**: Generate accountability reports for sponsors and auditors

## Future Enhancements

- Integration with randomization and trial supply management (RTSM) systems
- Automated temperature excursion alerts
- Real-time sponsor notifications
- Mobile dispensing verification
- Barcode/RFID tracking integration
- Predictive inventory management

## Contributing

Contributions are welcome! Please follow clinical research best practices and ensure all changes maintain regulatory compliance requirements.

## License

This project is licensed under the MIT License.

## Disclaimer

This smart contract system is designed to assist with investigational drug accountability but does not replace the need for proper pharmacy oversight, IRB approval, protocol compliance, and regulatory guidance. Users are responsible for ensuring their operations comply with all applicable regulations including FDA 21 CFR Part 312 and ICH-GCP guidelines.

## Support

For questions or support, please open an issue in the GitHub repository or contact the development team.

## References

- [FDA 21 CFR Part 312 - Investigational New Drug Application](https://www.accessdata.fda.gov/scripts/cdrh/cfdocs/cfcfr/CFRSearch.cfm?CFRPart=312)
- [ICH-GCP Guidelines](https://www.ich.org/page/efficacy-guidelines)
- [Stacks Blockchain Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
