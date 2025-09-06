  import { network } from "hardhat";

  // Connect to MegaETH network
  const { ethers } = await network.connect({
    network: "sepolia",
    chainType: "l1",
  });


  async function main() {
    console.log("Deploying EscrowContract");
    
    const [deployer] = await ethers.getSigners();
    console.log("Deploying with account:", deployer.address);
    
    // Check balance
    const balance = await ethers.provider.getBalance(deployer.address);
    console.log("Account balance:", ethers.formatEther(balance), "ETH");
    
    // Deploy the contract
    const EscrowContract = await ethers.getContractFactory("EscrowContract");
    console.log("Deploying EscrowContract...");
    
    const escrow = await EscrowContract.deploy();
    await escrow.waitForDeployment();
    
    const address = await escrow.getAddress();
    console.log("EscrowContract deployed to:", address);
    
    // Optional: Verify the deployment
    const deployedCode = await ethers.provider.getCode(address);
    if (deployedCode === "0x") {
      console.error("Contract deployment failed - no bytecode at address");
    } else {
      console.log("Contract deployed successfully!");
    }
  }

  main().catch((error) => {
    console.error("Deployment failed:", error);
    process.exitCode = 1;
  });