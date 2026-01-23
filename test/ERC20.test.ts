import { expect } from "chai";
import { network } from "hardhat";

const { ethers } = await network.connect();

describe("ERC20 Token", function () {
  let owner: any;
  let address1: any;
  let address2: any;
  
  let erc20Token: any;


  beforeEach(async () => {
    [owner, address1, address2] = await ethers.getSigners();

    erc20Token = await ethers.deployContract("ERC20", ["MockERC20", "mERC20"]);
    await erc20Token.waitForDeployment();
    
  })

  describe("Deployment", async () => {
    it("Should emit the TokenCreated event when deployed the contract", async function () {
      await expect(erc20Token.deploymentTransaction()).to.emit(erc20Token, "TokenCreated").withArgs("MockERC20", "mERC20");
    });

    it("Should have set 'MockERC20' as the name", async () => {
      expect(await erc20Token.name()).to.equal("MockERC20");
    });

    it("Should have set 'mERC20' as the symbol", async () => {
      expect(await erc20Token.symbol()).to.equal("mERC20");
    });

    it("Should have set the totalSupply to 0", async () => {
      expect(await erc20Token.totalSupply()).to.equal(0);
    });

    it("Should have set decimals to 18", async () => {
      expect(await erc20Token.decimals()).to.equal(18);
    });
  });

  describe("Mint", async () => {
    it("Should mint the specified amount of tokens for the user", async () => {
      const tokenAmt = ethers.parseEther("20");
      await erc20Token.mint(address1, tokenAmt)

      expect(await erc20Token.balanceOf(address1)).to.equal(tokenAmt);
    });

    it("Should increase the totalSupply of the token", async () => {
      const tokenAmt = ethers.parseEther("20");
      await erc20Token.mint(address1, tokenAmt)
      
      expect(await erc20Token.totalSupply()).to.equal(tokenAmt);
    });

    it("Should fail if it's an invalid address", async () => {
      
      await expect(erc20Token.mint(ethers.ZeroAddress, ethers.parseEther("20"))).to.be.revertedWithCustomError(erc20Token, "InvalidAddress");
    });

    it("Should not increase the balance of any other address but address1", async () => {
      const tokenAmt = ethers.parseEther("20");
      await erc20Token.mint(address1, tokenAmt);

      expect(await erc20Token.balanceOf(address1)).to.equal(tokenAmt);
      expect(await erc20Token.balanceOf(address2)).to.equal(0n);
      expect(await erc20Token.balanceOf(owner)).to.equal(0n);
    });
  });

  describe("Burn", async () => {
    it("Should burn the tokens that were specified by the user", async () => {
      const tokenAmt = ethers.parseEther("10");
      await erc20Token.mint(address1, tokenAmt);

      await erc20Token.connect(address1).burn(address1, tokenAmt);
      expect(await erc20Token.balanceOf(address1)).to.equal(0);
    });

    it("Should revert with UnauthorizedAction error if someone other than the token holder tries to burn their tokens", async () => {
      await erc20Token.mint(address1, ethers.parseEther("10"));

      await expect(erc20Token.connect(address2).burn(address1, ethers.parseEther("5"))).to.be.revertedWithCustomError(erc20Token, "UnauthorizedAction");
    });

    it("Should reduce the balance of the address that has burnt its tokens", async () => {
      await erc20Token.mint(address1, ethers.parseEther("10"));
      await erc20Token.connect(address1).burn(address1, ethers.parseEther("5"));

      expect(await erc20Token.balanceOf(address1)).to.equal(ethers.parseEther("5"));
    });

    it("Should reduce the totalSupply by the tokens burnt", async () => {
      await erc20Token.mint(address1, ethers.parseEther("20"));
      const totalSupply = await erc20Token.totalSupply();
      const burntTokens = ethers.parseEther("5");
      const newSupply = totalSupply - burntTokens;

      await erc20Token.connect(address1).burn(address1, burntTokens);
      expect(await erc20Token.totalSupply()).to.equal(newSupply);
    });

    it("Should fail if it's an invalid address", async () => {
      await erc20Token.mint(address1, ethers.parseEther("20"));

      await expect(erc20Token.burn(ethers.ZeroAddress, ethers.parseEther("20"))).to.be.revertedWithCustomError(erc20Token, "InvalidAddress");
    });
  });

  describe("Approve", async () => {
    it("Should approve the spender by the owner", async () => {
      await erc20Token.mint(address1, ethers.parseEther("20"));
      await erc20Token.connect(address1).approve(address2, ethers.parseEther("2"));

      expect(await erc20Token.allowance(address1, address2)).to.equal(ethers.parseEther("2"));
    });
  });

  describe("Tranfer", async () => {
    it("Should transfer tokens from one address to another", async () => {
      await erc20Token.mint(address1, ethers.parseEther("20"));
      await erc20Token.connect(address1).transfer(address2, ethers.parseEther("10"));
      
      expect(await erc20Token.balanceOf(address1)).to.equal(ethers.parseEther("10"));
      expect(await erc20Token.balanceOf(address2)).to.equal(ethers.parseEther("10"));
    });

    it("Should not let anyone transfer if they do not have sufficient balance", async () => {
      await expect(erc20Token.connect(address1).transfer(address2, ethers.parseEther("20"))).to.be.revertedWithCustomError(erc20Token, "AmountExceedsBalance");
    });

    it("Should fail if any of the addresses is invalid", async () => {
      await expect(erc20Token.connect(address1).transfer(ethers.ZeroAddress, ethers.parseEther("20"))).to.be.revertedWithCustomError(erc20Token, "InvalidAddress");
    });
  });
});
