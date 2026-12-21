using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace WeCollab.Api.Data.Migrations
{
    /// <inheritdoc />
    public partial class CreatorOnboarding : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Guid>(
                name: "CreatorId",
                table: "SupportTickets",
                type: "uuid",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "ReviewNote",
                table: "Creators",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "ReviewStatus",
                table: "Creators",
                type: "text",
                nullable: false,
                defaultValue: "Approved");

            migrationBuilder.CreateTable(
                name: "BlockedVenues",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CreatorId = table.Column<Guid>(type: "uuid", nullable: false),
                    BusinessId = table.Column<Guid>(type: "uuid", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_BlockedVenues", x => x.Id);
                });

            migrationBuilder.CreateIndex(
                name: "IX_BlockedVenues_CreatorId_BusinessId",
                table: "BlockedVenues",
                columns: new[] { "CreatorId", "BusinessId" },
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "BlockedVenues");

            migrationBuilder.DropColumn(
                name: "CreatorId",
                table: "SupportTickets");

            migrationBuilder.DropColumn(
                name: "ReviewNote",
                table: "Creators");

            migrationBuilder.DropColumn(
                name: "ReviewStatus",
                table: "Creators");
        }
    }
}
