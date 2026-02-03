A decentralized loyalty rewards system built on Stacks blockchain using Clarity smart contracts. MarketFi enables merchants to create loyalty programs and reward customers with redeemable tokens for their purchases and community participation.

## Overview

MarketFi is a community-driven marketplace rewards platform that incentivizes customer loyalty through blockchain-based tokens. Customers earn loyalty points for purchases, referrals, and community activities, which can be redeemed for discounts or special offers from participating merchants.

## Features

### Core Functionality
- **User Registration**: Customers can register and create profiles
- **Merchant Management**: Businesses can register as merchants and manage their reward programs
- **Loyalty Token System**: Earn and redeem loyalty tokens for purchases and activities
- **Point Tracking**: Track earnings, spending, and balance history
- **Merchant Rewards**: Configurable reward rates per merchant
- **Administrative Controls**: Contract owner can manage system parameters

### Smart Contract Capabilities
- Mint loyalty tokens for customer activities
- Burn tokens when customers redeem rewards
- Track user balances and transaction history
- Manage merchant registration and reward configurations
- Implement spending limits and validation rules
- Maintain system-wide statistics and metrics

## Technical Architecture

### Contract Structure
- **Main Contract**: `market-rewards.clar` - Core loyalty system logic
- **Data Management**: Maps and variables for user/merchant data
- **Token Management**: Fungible token implementation for loyalty points
- **Access Control**: Owner-only functions for system administration

### Key Data Structures
- **Users**: Profile information and loyalty token balances
- **Merchants**: Business profiles and reward configurations  
- **Transactions**: History of earnings and redemptions
- **System Stats**: Global metrics and totals

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js (for testing)
- Git

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd marketfi
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

## Usage

### For Customers
1. Register as a user in the system
2. Make purchases at participating merchants
3. Earn loyalty tokens automatically
4. Redeem tokens for discounts and rewards
5. Track your balance and transaction history

### For Merchants  
1. Register your business in the system
2. Configure reward rates and policies
3. Validate customer purchases to award tokens
4. Manage your loyalty program settings
5. Track customer engagement metrics

### For Administrators
1. Manage system-wide settings
2. Add/remove merchants from the platform
3. Adjust global reward parameters
4. Monitor system usage and statistics
5. Handle dispute resolution

## Contract Functions

### Public Functions
- `register-user` - Register a new customer
- `register-merchant` - Register a new business  
- `earn-tokens` - Award tokens for customer activities
- `redeem-tokens` - Spend tokens for rewards
- `transfer-tokens` - Transfer tokens between users

### Read-Only Functions
- `get-user-balance` - Check user token balance
- `get-merchant-info` - View merchant details
- `get-system-stats` - View global statistics
- `get-transaction-history` - View user transaction history

### Admin Functions
- `set-reward-rate` - Configure merchant reward rates
- `update-merchant-status` - Enable/disable merchants
- `set-system-parameters` - Adjust global settings

## Testing

The project includes comprehensive tests covering:
- User registration and management
- Merchant onboarding and configuration
- Token earning and redemption flows
- Administrative functions
- Error handling and edge cases

Run tests with:
```bash
clarinet test
```

## Configuration

Key configuration files:
- `Clarinet.toml` - Clarinet project settings
- `package.json` - Node.js dependencies and scripts
- `settings/*.toml` - Network-specific configurations

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## Security Considerations

- All monetary operations include proper validation
- Access controls prevent unauthorized actions
- Integer overflow protection on token operations
- Input validation on all public functions
- Emergency pause functionality for system maintenance

## License

MIT License - see LICENSE file for details

## Support

For questions or support, please open an issue in the GitHub repository.

---

Built with ❤️ using Clarity and Stacks blockchain technology.