using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace BookBorrow.Services.Database.Migrations
{
    /// <inheritdoc />
    public partial class PickupCode : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "PickupCode",
                table: "Loans",
                type: "nvarchar(8)",
                maxLength: 8,
                nullable: true);

            migrationBuilder.Sql("UPDATE Loans SET PickupCode = LEFT(REPLACE(CONVERT(varchar(36), NEWID()), '-', ''), 8) WHERE Status = 'Approved'");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "PickupCode",
                table: "Loans");
        }
    }
}
