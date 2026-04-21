const Registry = artifacts.require("DeMCPRegistry");
const Escrow = artifacts.require("DeMCPEscrow");
const Token = artifacts.require("MockToken");

module.exports = async function (deployer) {
  await deployer.deploy(Token);
  const token = await Token.deployed();

  await deployer.deploy(Registry);
  await deployer.deploy(Escrow, token.address);
};
