using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using Backend_PCM_347.Models;

namespace Backend_PCM_347.Data
{
    public class AppDbContext : IdentityDbContext<Members>
    {
        public AppDbContext(DbContextOptions<AppDbContext> options) : base(options)
        {
        }

        public DbSet<WalletTransaction> WalletTransactions { get; set; }
    }
}