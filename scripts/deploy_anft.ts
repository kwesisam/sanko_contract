import { network } from "hardhat";

// Connect to MegaETH network
const { ethers } = await network.connect({
  network: "megaeth",
  chainType: "l1",
});

async function main() {
  console.log("Deploying ArtisanProductNFT to MegaETH");

  const [deployer] = await ethers.getSigners();
  console.log("Deploying with account:", deployer.address);

  const balance = await ethers.provider.getBalance(deployer.address);
  console.log("Account balance:", ethers.formatEther(balance), "ETH");

  const ArtisanProductNFT = await ethers.getContractFactory(
    "ArtisanProductNFT"
  );
  console.log("Deploying ArtisanProductNFT...");

  const nft = await ArtisanProductNFT.deploy();
  await nft.waitForDeployment();

  const address = await nft.getAddress();
  console.log("ArtisanProductNFT deployed to:", address);
}

main().catch((error) => {
  console.error("Deployment failed:", error);
  process.exitCode = 1;
});
