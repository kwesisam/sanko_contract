import { network } from "hardhat";

// Connect to Sepolia (or MegaETH if that's what you meant)
const { ethers } = await network.connect({
  network: "sepolia",
  chainType: "l1",
});

async function main() {
  console.log("Deploying AuthenticityCertificate...");

  const [deployer] = await ethers.getSigners();
  console.log("Deploying with account:", deployer.address);

  const balance = await ethers.provider.getBalance(deployer.address);
  console.log("Account balance:", ethers.formatEther(balance), "ETH");

  const AuthenticityCertificate = await ethers.getContractFactory("AuthenticityCertificate");

  const nft = await AuthenticityCertificate.deploy(deployer.address);
  await nft.waitForDeployment();

  const address = await nft.getAddress();
  console.log("✅ AuthenticityCertificate deployed to:", address);
}

main().catch((error) => {
  console.error("Deployment failed:", error);
  process.exitCode = 1;
});
