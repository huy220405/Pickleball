using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace Backend_PCM_347.Models
{
    [Table("347_WalletTransactions")]
    public class WalletTransaction
    {
        [Key]
        public int Id { get; set; }

        // Liên kết với Members
        public string MemberId { get; set; }
        [ForeignKey("MemberId")]
        public Members Member { get; set; }

        [Column(TypeName = "decimal(18, 2)")]
        public decimal Amount { get; set; } // Số tiền (+ hoặc -)

        public string Type { get; set; } // Deposit, Payment, Refund...
        public string Status { get; set; } = "Pending"; // Pending, Completed
        public string? Description { get; set; }
        public DateTime CreatedDate { get; set; } = DateTime.Now;
    }
}
