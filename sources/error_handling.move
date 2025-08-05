module proj_addr::TokenStaking {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;

    // Contract address constant
    const CONTRACT_ADDRESS: address = @0x1;

    // Error codes for comprehensive error handling
    const E_INSUFFICIENT_BALANCE: u64 = 1;
    const E_INSUFFICIENT_STAKED_AMOUNT: u64 = 2;
    const E_STAKE_NOT_FOUND: u64 = 3;
    const E_ZERO_AMOUNT: u64 = 4;

    /// Struct representing a user's staking position
    struct StakePosition has store, key {
        staked_amount: u64,     // Amount of tokens currently staked
        reward_balance: u64,    // Accumulated rewards
    }

    /// Function to stake tokens with comprehensive error handling
    public fun stake_tokens(user: &signer, amount: u64) acquires StakePosition {
        let user_addr = signer::address_of(user);
        
        // Error handling: Check for zero amount
        assert!(amount > 0, E_ZERO_AMOUNT);
        
        // Error handling: Check if user has sufficient balance
        assert!(coin::balance<AptosCoin>(user_addr) >= amount, E_INSUFFICIENT_BALANCE);

        // Initialize or update stake position
        if (!exists<StakePosition>(user_addr)) {
            let stake_position = StakePosition {
                staked_amount: 0,
                reward_balance: 0,
            };
            move_to(user, stake_position);
        };

        let stake_position = borrow_global_mut<StakePosition>(user_addr);
        
        // Update staked amount (tokens remain in user's account for simplicity)
        stake_position.staked_amount = stake_position.staked_amount + amount;
    }

    /// Function to unstake tokens with comprehensive error handling and recovery
    public fun unstake_tokens(user: &signer, amount: u64) acquires StakePosition {
        let user_addr = signer::address_of(user);
        
        // Error handling: Check for zero amount
        assert!(amount > 0, E_ZERO_AMOUNT);
        
        // Error handling: Check if stake position exists
        assert!(exists<StakePosition>(user_addr), E_STAKE_NOT_FOUND);

        let stake_position = borrow_global_mut<StakePosition>(user_addr);
        
        // Error handling: Check sufficient staked amount
        assert!(stake_position.staked_amount >= amount, E_INSUFFICIENT_STAKED_AMOUNT);

        // Calculate and add rewards (simple 10% reward system)
        let rewards = (amount * 10) / 100;
        stake_position.reward_balance = stake_position.reward_balance + rewards;
        
        // Update staked amount
        stake_position.staked_amount = stake_position.staked_amount - amount;
    }
}