const hre = require("hardhat");

async function main() {
    // Example candidates
    const candidateNames = ["Alice", "Bob", "Charlie"];

    // Compile and get contract factory
    const Voting = await hre.ethers.getContractFactory("CampusVoting");

    // Deploy the contract
    const voting = await Voting.deploy(candidateNames);

    // ✅ ethers v6 change: wait for deployment
    await voting.waitForDeployment();

    console.log("CampusVoting deployed to:", await voting.getAddress());
}

// Run the script and handle errors
main()
    .then(() => process.exit(0))
    .catch((error) => {
        console.error(error);
        process.exit(1);
    });
