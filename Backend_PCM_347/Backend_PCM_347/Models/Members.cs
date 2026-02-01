using Microsoft.AspNetCore.Identity;
using System.ComponentModel.DataAnnotations.Schema;

namespace Backend_PCM_347.Models
{
    // Table name theo MSSV đuôi 347
    [Table("347_Members")]
    public class Members : IdentityUser
    {
        public string FullName { get; set; }
        public DateTime JoinDate { get; set; } = DateTime.Now;
        public string? AvatarUrl { get; set; }
        public bool IsActive { get; set; } = true;

        // --- Phần Ví tiền & Hạng (Quan trọng) ---
        [Column(TypeName = "decimal(18, 2)")]
        public decimal WalletBalance { get; set; } = 0; // Số dư ví

        [Column(TypeName = "decimal(18, 2)")]
        public decimal TotalSpent { get; set; } = 0; // Tổng chi tiêu

        public string Tier { get; set; } = "Standard"; // Hạng thành viên
    }
}

