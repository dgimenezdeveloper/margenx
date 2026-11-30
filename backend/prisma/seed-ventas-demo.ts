/// <reference types="node" />
import "dotenv/config";
import { PrismaClient } from "@prisma/client";
import { buildDemoSales, createRng, type DemoProduct, type SalesIdSpace } from "./seed-ventas-demo-data";

// Módulo de ventas (ADR-010) de las cuentas sembradas: script independiente.
// Requiere las cuentas ya sembradas: la Demo con seed-demo.ts, y Panadería Central y
// Química GyJ con seed.ts. Solo toca las cuentas elegidas.
//
//   SEED_VENTAS_CUENTAS: "demo" (por defecto), "todas", o una lista separada por comas
//     de demo, panaderia y quimica.
//   SEED_VENTAS_MODO="cargar" (por defecto): borra las ventas y los turnos de caja
//     de cada cuenta, carga 21 días de ventas y turnos cerrados que terminan ayer y
//     prende su excepción "sales". Volver a correrlo reinicia el escenario.
//   SEED_VENTAS_MODO="apagar": apaga la excepción "sales" sin borrar nada.
//
// Mismas protecciones que seed.ts: SEED_CONFIRM_TARGET con el host:puerto/base exacto
// y, con NODE_ENV=production, ALLOW_PRODUCTION_SEED=true.

interface SalesAccount {
  id: string;
  businessName: string;
  slug: string;
  /** Script que siembra la cuenta, para el mensaje de error si falta. */
  seededBy: string;
  users: { admin: string; collaborator: string };
  idSpace: SalesIdSpace;
  rngSeed: number;
}

const ACCOUNTS: Record<string, SalesAccount> = {
  demo: {
    id: "31a00000-0000-4000-8000-000000000001",
    businessName: "Demo MargenX",
    slug: "demo-margenx",
    seededBy: "seed-demo.ts",
    users: { admin: "31d00001-0000-4000-8000-000000000001", collaborator: "31d00001-0000-4000-8000-000000000002" },
    idSpace: "33",
    rngSeed: 20261122,
  },
  panaderia: {
    id: "30a00000-0000-4000-8000-000000000001",
    businessName: "Panadería Central",
    slug: "panaderia-central",
    seededBy: "seed.ts",
    users: { admin: "30d00001-0000-4000-8000-000000000001", collaborator: "30d00001-0000-4000-8000-000000000002" },
    idSpace: "34",
    rngSeed: 20261128,
  },
  quimica: {
    id: "30a00000-0000-4000-8000-000000000002",
    businessName: "Química GyJ",
    slug: "quimica-gyj",
    seededBy: "seed.ts",
    users: { admin: "30d00002-0000-4000-8000-000000000001", collaborator: "30d00002-0000-4000-8000-000000000002" },
    idSpace: "35",
    rngSeed: 20261129,
  },
};
const DAYS = 21;
const MAX_PRODUCTS = 12;
const CHUNK = 500;

const prisma = new PrismaClient();

function confirmDatabaseTarget() {
  if (process.env.NODE_ENV === "production" && process.env.ALLOW_PRODUCTION_SEED !== "true") {
    throw new Error(
      "Seed bloqueado: NODE_ENV=production. Para cargar las ventas de la Demo en producción, " +
      "configurá ALLOW_PRODUCTION_SEED=true explícitamente.",
    );
  }

  const connection = process.env.DATABASE_URL;
  if (!connection) {
    throw new Error("Falta DATABASE_URL. No se realizó la carga.");
  }

  const url = new URL(connection);
  if (!["postgres:", "postgresql:"].includes(url.protocol)) {
    throw new Error("El seed requiere una conexión PostgreSQL.");
  }

  const database = decodeURIComponent(url.pathname.slice(1));
  if (!url.hostname || !database) {
    throw new Error("DATABASE_URL debe indicar un host y una base de datos.");
  }

  // No muestra usuario, contraseña ni parámetros de conexión.
  const target = url.hostname + ":" + (url.port || "5432") + "/" + database;

  if (process.env.SEED_CONFIRM_TARGET !== target) {
    throw new Error(
      "Carga no autorizada. Destino detectado: " + target +
      ". Verificá que sea la base correcta y configurá SEED_CONFIRM_TARGET con ese valor exacto.",
    );
  }

  console.log("Destino confirmado:", target);
}

/** Primer día de la carga, a las 00:00 UTC: los 21 días terminan ayer. */
function firstDay(now: Date): Date {
  const today = Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate());
  return new Date(today - DAYS * 24 * 60 * 60 * 1000);
}

function chunks<T>(rows: T[]): T[][] {
  const out: T[][] = [];
  for (let i = 0; i < rows.length; i += CHUNK) out.push(rows.slice(i, i + CHUNK));
  return out;
}

/** Cuentas de SEED_VENTAS_CUENTAS, en el orden de ACCOUNTS. */
function selectedAccounts(value: string | undefined): SalesAccount[] {
  const raw = (value ?? "demo").trim();
  const keys = raw === "todas" ? Object.keys(ACCOUNTS) : raw.split(",").map((key) => key.trim()).filter(Boolean);
  const unknown = keys.filter((key) => !(key in ACCOUNTS));
  if (keys.length === 0 || unknown.length > 0) {
    throw new Error('SEED_VENTAS_CUENTAS debe ser "todas" o una lista de: ' + Object.keys(ACCOUNTS).join(", ") + ".");
  }
  return Object.keys(ACCOUNTS).filter((key) => keys.includes(key)).map((key) => ACCOUNTS[key]!);
}

async function seedAccount(target: SalesAccount, mode: "cargar" | "apagar") {
  const counts = await prisma.$transaction(async (tx) => {
    const account = await tx.account.findUnique({ where: { id: target.id } });
    if (!account || account.slug !== target.slug || account.businessName !== target.businessName) {
      throw new Error("No está la cuenta " + target.businessName + ". Sembrá primero " + target.seededBy + ".");
    }
    const accountId = target.id;

    if (mode === "cargar") {
      const users = await tx.user.findMany({
        where: { accountId, id: { in: [target.users.admin, target.users.collaborator] } },
        select: { id: true },
      });
      const ids = new Set(users.map((user) => user.id));
      if (!ids.has(target.users.admin)) {
        throw new Error("Falta el administrador de " + target.businessName + ". Sembrá primero " + target.seededBy + ".");
      }

      const rows = await tx.product.findMany({
        where: { accountId, ingredients: { some: {} }, salePrice: { gt: 0 }, cost: { gt: 0 }, marginPercent: { gt: 0 } },
        select: { id: true, name: true, salePrice: true, cost: true, marginPercent: true },
        orderBy: { name: "asc" },
        take: MAX_PRODUCTS,
      });
      const products: DemoProduct[] = rows.map((row) => ({
        id: row.id,
        name: row.name,
        salePrice: row.salePrice.toFixed(2),
        cost: row.cost.toFixed(2),
        marginPercent: row.marginPercent.toFixed(2),
      }));

      const { shifts, sales, items } = buildDemoSales({
        products,
        users: { admin: target.users.admin, collaborator: ids.has(target.users.collaborator) ? target.users.collaborator : null },
        firstDay: firstDay(new Date()),
        days: DAYS,
        rng: createRng(target.rngSeed),
        idSpace: target.idSpace,
      });

      // Reinicia el escenario: solo las ventas y los turnos de esta cuenta.
      await tx.saleItem.deleteMany({ where: { sale: { accountId } } });
      await tx.sale.deleteMany({ where: { accountId } });
      await tx.cashShift.deleteMany({ where: { accountId } });

      for (const part of chunks(shifts)) {
        await tx.cashShift.createMany({ data: part.map((shift) => ({ ...shift, accountId })) });
      }
      for (const part of chunks(sales)) {
        await tx.sale.createMany({ data: part.map((sale) => ({ ...sale, accountId })) });
      }
      for (const part of chunks(items)) {
        await tx.saleItem.createMany({ data: part });
      }
    }

    await tx.accountFeature.upsert({
      where: { accountId_feature: { accountId, feature: "sales" } },
      create: { accountId, feature: "sales", enabled: mode === "cargar" },
      update: { enabled: mode === "cargar" },
    });

    return [
      { tabla: "AccountFeature sales", total: mode === "cargar" ? "prendida" : "apagada" },
      { tabla: "CashShift", total: await tx.cashShift.count({ where: { accountId } }) },
      { tabla: "Sale", total: await tx.sale.count({ where: { accountId } }) },
      { tabla: "Sale anuladas", total: await tx.sale.count({ where: { accountId, status: "VOIDED" } }) },
      { tabla: "SaleItem", total: await tx.saleItem.count({ where: { sale: { accountId } } }) },
    ];
  }, { timeout: 60000 });

  console.log("Seed de ventas (" + mode + ") completado para la cuenta " + target.businessName + ".");
  console.table(counts);
}

async function main() {
  confirmDatabaseTarget();
  const mode = process.env.SEED_VENTAS_MODO ?? "cargar";
  if (mode !== "cargar" && mode !== "apagar") {
    throw new Error('SEED_VENTAS_MODO debe ser "cargar" o "apagar".');
  }
  // Valida la lista entera antes de tocar ninguna cuenta.
  const accounts = selectedAccounts(process.env.SEED_VENTAS_CUENTAS);
  for (const account of accounts) {
    await seedAccount(account, mode);
  }
}

main()
  .catch((error: unknown) => {
    console.error(error instanceof Error ? error.message : error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
