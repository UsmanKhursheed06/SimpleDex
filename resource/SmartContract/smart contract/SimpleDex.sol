// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

interface IERC20 {
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function transfer(address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

/// @title SimpleDex - Minimal demo decentralized exchange
/// @notice This contract demonstrates a very basic token swap function (NOT production-ready).
/// @dev Uses a fixed 1:1 swap ratio between two ERC20 tokens. No slippage, no liquidity pools.
contract SimpleDex {
    /// @notice Emitted whenever a swap occurs
    event Swap(
        address indexed user,
        address indexed tokenIn,
        address indexed tokenOut,
        uint256 amountIn,
        uint256 amountOut
    );

    /// @notice Swap tokens at a fixed 1:1 ratio
    /// @dev The DEX must already hold enough liquidity of `tokenOut`
    /// @param tokenIn The address of the ERC20 token the user is sending
    /// @param tokenOut The address of the ERC20 token the user wants to receive
    /// @param amountIn The amount of `tokenIn` to swap
    function swap(address tokenIn, address tokenOut, uint256 amountIn) external {
        require(amountIn > 0, "Amount must be greater than zero");
        require(tokenIn != tokenOut, "Tokens must be different");
        //Pull `tokenIn` from the user into the DEX
        bool successIn = IERC20(tokenIn).transferFrom(msg.sender, address(this), amountIn);
        require(successIn, "TokenIn transfer failed");
        //Ensure DEX has enough `tokenOut` balance to give back
        uint256 dexBalance = IERC20(tokenOut).balanceOf(address(this));
        require(dexBalance >= amountIn, "Insufficient tokenOut liquidity");
        //Send `tokenOut` back to the user (1:1 ratio)
        bool successOut = IERC20(tokenOut).transfer(msg.sender, amountIn);
        require(successOut, "TokenOut transfer failed");
        //Emit event for off-chain tracking
        emit Swap(msg.sender, tokenIn, tokenOut, amountIn, amountIn);
    }
}
