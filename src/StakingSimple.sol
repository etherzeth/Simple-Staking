// SDPX-License-Identifier: MIT

pragma solidity ^0.8.19;

/**
 * - Fixed rewardRate (tokens per second)
 * - accRewardPerShare model
 * - rewardDebt model
 * - Simple stake, withdraw, claim
 * - No extra features (for learning)
 */


// Inheritance
interface IERC20 {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
}

contract SimpleStaking {
    /* ========== STATE VARIABLES ========== */

    IERC20 public stakingToken;
    IERC20 public rewardToken;

    uint256 public rewardRate;              // token per second 
    uint256 public lastUpdateTime;          // last time pool updated
    uint256 public accRewardPerShare;       // accumulate rewards per share
    uint256 public constant ACC = 1e18;     // precision

    uint256 public totalStaked;

    mapping(address => uint256) public stakeOf;
    mapping(address => uint256) public rewardDebt;

    /* ========== CONSTRUCTOR ========== */    

    constructor(address _stake, address _reward, uint256 _rewardRate) {
        stakingToken = IERC20(_stake);
        rewardToken = IERC20(_reward);
        rewardRate = _rewardRate;
        lastUpdateTime = block.timestamp;
    }

    /* ========== INTERNAL POOL UPDATE ========== */  

    function updatePool() internal {
        if (block.timestamp <= lastUpdateTime) return;

        if (totalStaked > 0) {
            uint256 elapsed = block.timestamp - lastUpdateTime;
            uint256 reward = elapsed * rewardRate;
            accRewardPerShare += (reward * ACC) / totalStaked;
        }
        lastUpdateTime = block.timestamp;
    }

    /* ========== STAKE TOKEN ========== */  

    function stake(uint256 amount) external {
        require(amount > 0, "stake=0"); 
        updatePool();

        uint256 userStake = stakeOf[msg.sender];

        if (userStake > 0) {
            uint256 pending = (userStake * accRewardPerShare) / ACC - rewardDebt[msg.sender];
            if (pending > 0) rewardToken.transfer(msg.sender, pending);
        }

        stakingToken.transferFrom(msg.sender, address(this), amount);
        stakeOf[msg.sender] = userStake + amount;
        totalStaked += amount;

        rewardDebt[msg.sender] = (stakeOf[msg.sender] * accRewardPerShare) / ACC;
    }

    /* ========== WITHDRAW TOKEN ========== */  

    function withdraw(uint256 amount) external {
        require(amount > 0, "amount=0");
        require(stakeOf[msg.sender] >= amount, "not enough staked");
        updatePool();

        uint256 userStake = stakeOf[msg.sender];
        uint256 pending = (userStake * accRewardPerShare) / ACC - rewardDebt[msg.sender];
        if (pending > 0) rewardToken.transfer(msg.sender, pending);

        stakeOf[msg.sender] = userStake - amount;
        totalStaked -= amount;
        stakingToken.transfer(msg.sender, amount);

        rewardDebt[msg.sender] = (stakeOf[msg.sender] * accRewardPerShare) / ACC;
    }

    /* ========== CLAIM TOKEN ========== */  

    function claim() external {
        updatePool();
        uint256 userStake = stakeOf[msg.sender];
        uint256 pending = (userStake * accRewardPerShare) / ACC - rewardDebt[msg.sender];
        require(pending > 0, "no rewards");
        rewardToken.transfer(msg.sender, pending);
        rewardDebt[msg.sender] = (userStake * accRewardPerShare) / ACC;
    }

    /* ========== VIEW PENDING ========== */  
    
    function pendingReward(address user) external view returns (uint256) {
        uint256 ARPS = accRewardPerShare;

        if (block.timestamp > lastUpdateTime && totalStaked > 0) {
            uint256 elapsed = block.timestamp - lastUpdateTime;
            uint256 reward = elapsed * rewardRate;
            ARPS += (reward * ACC) / totalStaked;
        }
        return (stakeOf[user] * ARPS) / ACC - rewardDebt[user]; 
    }
}