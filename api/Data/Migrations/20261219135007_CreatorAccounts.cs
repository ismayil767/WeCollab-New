using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace WeCollab.Api.Data.Migrations
{
    /// <inheritdoc />
    public partial class CreatorAccounts : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Guid>(
                name: "UserId",
                table: "Creators",
                type: "uuid",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "CreatorRating",
                table: "Bookings",
                type: "integer",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_Creators_UserId",
                table: "Creators",
                column: "UserId",
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Creators_UserId",
                table: "Creators");

            migrationBuilder.DropColumn(
                name: "UserId",
                table: "Creators");

            migrationBuilder.DropColumn(
                name: "CreatorRating",
                table: "Bookings");
        }
    }
}
