import { network } from "hardhat";

// Connect to MegaETH network
const { ethers } = await network.connect({
  network: "megaeth",
  chainType: "l1",
});

async function main() {
  console.log("Deploying SankofaNFT to MegaETH");
  
  const [deployer] = await ethers.getSigners();
  console.log("Deploying with account:", deployer.address);
  
  // Check balance
  const balance = await ethers.provider.getBalance(deployer.address);
  console.log("Account balance:", ethers.formatEther(balance), "ETH");
  
  const SankofaNFT = await ethers.getContractFactory("SankofaNFT");
  console.log("Deploying SankofaNFT...");
  
  const nft = await SankofaNFT.deploy();
  
  // Use waitForDeployment() instead of deployed() for ethers v6
  await nft.waitForDeployment();
  
  // Use getAddress() method instead of address property for ethers v6
  const address = await nft.getAddress();
  console.log("SankofaNFT deployed to:", address);
}

main().catch((error) => {
  console.error("Deployment failed:", error);
  process.exitCode = 1;
});