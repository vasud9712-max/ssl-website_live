const { PrismaClient } = require("@prisma/client");

const prisma = new PrismaClient();

async function main() {
  const oldAdmin = await prisma.user.findUnique({
    where: { email: "admin@trustshieldssl.example" }
  });
  const newAdmin = await prisma.user.findUnique({
    where: { email: "admin@shieldxssl.com" }
  });

  if (oldAdmin && !newAdmin) {
    await prisma.user.update({
      where: { id: oldAdmin.id },
      data: { email: "admin@shieldxssl.com", name: "ShieldxSSL Admin", company: "ShieldxSSL" }
    });
  }

  await prisma.emailTemplate.updateMany({
    where: { body: { contains: "trustshieldssl.example" } },
    data: { body: "Hi {{name}}, your ShieldxSSL account is ready." }
  });
}

main()
  .catch((error) => {
    console.error(error);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
