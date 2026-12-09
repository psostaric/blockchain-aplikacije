import type { HardhatEthersSigner } from "@nomicfoundation/hardhat-ethers/types";
import { expect } from "chai";
import { network } from "hardhat";
import type { EventGate } from "../types/ethers-contracts/index.js";

const { ethers } = await network.connect();

const POCETNA_KOLICINA = ethers.parseUnits("1000000", 18);

describe("EventGate token", function () {
  let token: EventGate;
  let vlasnik: HardhatEthersSigner;
  let admin: HardhatEthersSigner;
  let nositelj: HardhatEthersSigner;
  let drugi: HardhatEthersSigner;

  beforeEach(async function () {
    [vlasnik, admin, nositelj, drugi] = await ethers.getSigners();
    token = await ethers.deployContract("EventGate", [nositelj.address]);
    await token.addAdmin(admin.address);
  });

  it("K1: izda se tocno 1.000.000 EVT s 18 decimala primatelju, bez funkcije za naknadno izdavanje", async function () {
    expect(await token.totalSupply()).to.equal(POCETNA_KOLICINA);
    expect(await token.balanceOf(nositelj.address)).to.equal(POCETNA_KOLICINA);
    expect(await token.decimals()).to.equal(18n);
    expect(token.interface.hasFunction("mint")).to.equal(false);
  });

  it("K2: transfer se odbija", async function () {
    await expect(token.connect(nositelj).transfer(drugi.address, 1n)).to.be.revertedWith("Token not transferable");
  });

  it("K2: transferFrom se odbija i uz prethodni approve", async function () {
    await token.connect(nositelj).approve(drugi.address, 1n);

    await expect(
      token.connect(drugi).transferFrom(nositelj.address, drugi.address, 1n),
    ).to.be.revertedWith("Token not transferable");
  });

  it("K3: spaljivanje vlastitih tokena smanjuje stanje i ukupnu kolicinu", async function () {
    const iznos = ethers.parseUnits("100", 18);

    await expect(token.connect(nositelj).burn(iznos))
      .to.emit(token, "TokensBurned")
      .withArgs(nositelj.address, iznos);

    expect(await token.balanceOf(nositelj.address)).to.equal(POCETNA_KOLICINA - iznos);
    expect(await token.totalSupply()).to.equal(POCETNA_KOLICINA - iznos);
  });

  it("K4: spaljivanje iznad vlastitog stanja se odbija", async function () {
    await expect(token.connect(nositelj).burn(POCETNA_KOLICINA + 1n)).to.be.revertedWith(
      "Insufficient token balance",
    );
    await expect(token.connect(drugi).burn(1n)).to.be.revertedWith("Insufficient token balance");
  });

  it("K5: racun koji nije vlasnik ne moze dodati administratora", async function () {
    await expect(token.connect(drugi).addAdmin(drugi.address)).to.be.revertedWith("Caller is not the owner");
    await expect(token.connect(admin).addAdmin(drugi.address)).to.be.revertedWith("Caller is not the owner");
  });

  it("K5: racun koji nije vlasnik ne moze ukloniti administratora", async function () {
    await expect(token.connect(drugi).removeAdmin(admin.address)).to.be.revertedWith("Caller is not the owner");
  });

  it("K6: administrator ne moze ukloniti vlasnika", async function () {
    await expect(token.connect(admin).removeAdmin(vlasnik.address)).to.be.revertedWith("Owner cannot be removed");
  });

  it("K7: racun koji nije administrator ne moze promijeniti pravilo cijene preprodaje", async function () {
    await expect(token.connect(drugi).setMaxResalePercentage(110n)).to.be.revertedWith(
      "Caller is not an administrator",
    );
  });

  it("K7: racun koji nije administrator ne moze mijenjati popis organizatora", async function () {
    await expect(token.connect(drugi).authorizeOrganizer(drugi.address)).to.be.revertedWith(
      "Caller is not an administrator",
    );
    await expect(token.connect(drugi).removeOrganizer(drugi.address)).to.be.revertedWith(
      "Caller is not an administrator",
    );
  });
});
