import type { HardhatEthersSigner } from "@nomicfoundation/hardhat-ethers/types";
import { expect } from "chai";
import { network } from "hardhat";
import type { EventGate, EventgateModul } from "../types/ethers-contracts/index.js";

const { ethers, networkHelpers } = await network.connect();

const CIJENA = 1000n;
const DOGADAJ = 1n;

describe("EventgateModul", function () {
  let token: EventGate;
  let modul: EventgateModul;
  let vlasnik: HardhatEthersSigner;
  let admin: HardhatEthersSigner;
  let organizator: HardhatEthersSigner;
  let kupac: HardhatEthersSigner;
  let drugi: HardhatEthersSigner;
  let primatelj: HardhatEthersSigner;
  let od: number;
  let doKada: number;

  beforeEach(async function () {
    [vlasnik, admin, organizator, kupac, drugi, primatelj] = await ethers.getSigners();
    token = await ethers.deployContract("EventGate", [vlasnik.address]);
    modul = await ethers.deployContract("EventgateModul", [await token.getAddress(), CIJENA, primatelj.address]);
    await token.addAdmin(admin.address);
    await token.connect(admin).authorizeOrganizer(organizator.address);

    const sada = await networkHelpers.time.latest();
    od = sada - 60;
    doKada = sada + 3600;
  });

  function izdaj(izdavatelj = organizator) {
    return modul
      .connect(izdavatelj)
      .issueMembership(kupac.address, DOGADAJ, "Eventora", "Koncert", "VIP", od, doKada);
  }

  function kupi(tko: HardhatEthersSigner, kolicina: bigint) {
    return modul.connect(tko).buyTickets(DOGADAJ, kolicina, { value: CIJENA * kolicina });
  }

  function kupiUPretprodaji(tko: HardhatEthersSigner, kolicina: bigint) {
    return modul.connect(tko).buyPresaleTickets(DOGADAJ, kolicina, { value: CIJENA * kolicina });
  }

  it("K8: ovlasteni organizator izda iskaznicu s metapodacima bez osobnih podataka", async function () {
    await expect(izdaj())
      .to.emit(modul, "MembershipIssued")
      .withArgs(1n, kupac.address, DOGADAJ, "Eventora", "Koncert", "VIP", od, doKada);

    expect(await modul.ownerOf(1n)).to.equal(kupac.address);
    expect(await modul.hasActiveMembership(kupac.address, DOGADAJ)).to.equal(true);

    const uri = await modul.tokenURI(1n);
    const json = Buffer.from(uri.replace("data:application/json;base64,", ""), "base64").toString();
    expect(JSON.parse(json)).to.deep.equal({
      projectName: "Eventora",
      eventName: "Koncert",
      membershipType: "VIP",
      validFrom: od,
      validUntil: doKada,
    });
  });

  it("K9: neovlasteni racun ne moze izdati iskaznicu", async function () {
    await expect(izdaj(drugi)).to.be.revertedWith("Organizer not authorized");
    await expect(izdaj(admin)).to.be.revertedWith("Organizer not authorized");
  });

  it("K10: druga aktivna iskaznica za istu adresu i dogadaj se odbija", async function () {
    await izdaj();

    await expect(izdaj()).to.be.revertedWith("Active membership already exists");
  });

  it("K11: kupac bez iskaznice ne moze kupiti u predprodaji", async function () {
    await expect(kupiUPretprodaji(kupac, 1n)).to.be.revertedWith("Membership required for presale");
  });

  it("K11: kupac s aktivnom iskaznicom moze kupiti u predprodaji", async function () {
    await izdaj();

    await expect(kupiUPretprodaji(kupac, 1n))
      .to.emit(modul, "PresaleTicketsPurchased")
      .withArgs(kupac.address, DOGADAJ, 1n, CIJENA);
  });

  it("K12: sesta ulaznica se odbija u predprodaji i u redovnoj prodaji", async function () {
    await izdaj();
    await kupiUPretprodaji(kupac, 3n);
    await kupi(kupac, 2n);

    await expect(kupi(kupac, 1n)).to.be.revertedWith("Ticket limit exceeded");
    await expect(kupiUPretprodaji(kupac, 1n)).to.be.revertedWith("Ticket limit exceeded");
  });

  it("K12: sesta ulaznica se odbija i pri kupnji preprodane", async function () {
    await kupi(drugi, 1n);
    await modul.connect(drugi).resellTicket(1n, CIJENA);
    await kupi(kupac, 5n);

    await expect(modul.connect(kupac).buyResaleTicket(1n, { value: CIJENA })).to.be.revertedWith(
      "Ticket limit exceeded",
    );
  });

  it("K13: preprodaja iznad 120 % se odbija, tocno 120 % prolazi", async function () {
    await kupi(kupac, 1n);

    await expect(modul.connect(kupac).resellTicket(1n, 1201n)).to.be.revertedWith("Resale price exceeds limit");
    await expect(modul.connect(kupac).resellTicket(1n, 1200n))
      .to.emit(modul, "TicketResold")
      .withArgs(1n, kupac.address, 1200n);
  });

  it("K14: preprodanu ulaznicu novi vlasnik ne moze ponovno preprodati", async function () {
    await kupi(kupac, 1n);
    await modul.connect(kupac).resellTicket(1n, CIJENA);
    await modul.connect(drugi).buyResaleTicket(1n, { value: CIJENA });

    await expect(modul.connect(drugi).resellTicket(1n, CIJENA)).to.be.revertedWith(
      "Ticket can only be resold once",
    );
  });

  it("K15: racun koji nije vlasnik ulaznice ne moze je preprodati", async function () {
    await kupi(kupac, 1n);

    await expect(modul.connect(drugi).resellTicket(1n, CIJENA)).to.be.revertedWith("Only ticket owner can resell");
  });

  it("K16: iskaznica se ne moze prenijeti nijednom funkcijom prijenosa", async function () {
    await izdaj();
    const veza = modul.connect(kupac);

    await expect(veza.transferFrom(kupac.address, drugi.address, 1n)).to.be.revertedWith(
      "Membership not transferable",
    );
    await expect(
      veza["safeTransferFrom(address,address,uint256)"](kupac.address, drugi.address, 1n),
    ).to.be.revertedWith("Membership not transferable");
    await expect(
      veza["safeTransferFrom(address,address,uint256,bytes)"](kupac.address, drugi.address, 1n, "0x"),
    ).to.be.revertedWith("Membership not transferable");
  });

  it("K17: administrator ne moze preprodati tudu ulaznicu", async function () {
    await kupi(kupac, 1n);

    await expect(modul.connect(admin).resellTicket(1n, CIJENA)).to.be.revertedWith(
      "Administrator cannot manage tickets or funds",
    );
  });

  it("K18: organizator izdavatelj opozove iskaznicu i tek tada moze izdati novu", async function () {
    await izdaj();
    await expect(izdaj()).to.be.revertedWith("Active membership already exists");

    await expect(modul.connect(organizator).revokeMembership(1n))
      .to.emit(modul, "MembershipRevoked")
      .withArgs(1n, kupac.address, DOGADAJ);

    expect(await modul.hasActiveMembership(kupac.address, DOGADAJ)).to.equal(false);
    await izdaj();
    expect(await modul.hasActiveMembership(kupac.address, DOGADAJ)).to.equal(true);
  });

  it("K18: administrator moze opozvati iskaznicu, a neovlasteni racun ne moze", async function () {
    await izdaj();

    await expect(modul.connect(drugi).revokeMembership(1n)).to.be.revertedWith("Not authorized to revoke");
    await modul.connect(admin).revokeMembership(1n);

    expect(await modul.hasActiveMembership(kupac.address, DOGADAJ)).to.equal(false);
  });

  it("K19: kupnja preprodane ulaznice mijenja vlasnika i placa prodavatelja", async function () {
    await kupi(kupac, 1n);
    await modul.connect(kupac).resellTicket(1n, 1200n);

    await expect(modul.connect(drugi).buyResaleTicket(1n, { value: 1200n })).to.changeEtherBalances(
      ethers,
      [drugi, kupac],
      [-1200n, 1200n],
    );
    expect((await modul.ticket(1n)).owner).to.equal(drugi.address);
  });

  it("K20: ulaznica koja nije ponudena ne moze se kupiti", async function () {
    await kupi(kupac, 1n);

    await expect(modul.connect(drugi).buyResaleTicket(1n, { value: CIJENA })).to.be.revertedWith(
      "Ticket not for sale",
    );
  });

  it("K20: iskoristena ponuda ne moze se ponovno kupiti", async function () {
    await kupi(kupac, 1n);
    await modul.connect(kupac).resellTicket(1n, CIJENA);
    await modul.connect(drugi).buyResaleTicket(1n, { value: CIJENA });

    await expect(modul.connect(admin).buyResaleTicket(1n, { value: CIJENA })).to.be.revertedWith(
      "Ticket not for sale",
    );
  });
});
