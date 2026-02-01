using Microsoft.AspNetCore.Mvc;
using Backend_PCM_347.Data;
using Backend_PCM_347.Models;
using Microsoft.EntityFrameworkCore;

namespace Backend_PCM_347.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class MembersController : ControllerBase
    {
        private readonly AppDbContext _context;

        public MembersController(AppDbContext context)
        {
            _context = context;
        }

        // 1. API ĐĂNG NHẬP (Login)
        // Logic: Nếu user chưa có thì tự tạo mới luôn (để test cho nhanh)
        [HttpPost("login")]
        public async Task<IActionResult> Login([FromBody] LoginRequest req)
        {
            var member = await _context.Users.FirstOrDefaultAsync(u => u.UserName == req.Username);

            if (member == null)
            {
                // Tạo user mới nếu chưa tồn tại
                member = new Members
                {
                    UserName = req.Username,
                    FullName = "Sinh viên " + req.Username,
                    WalletBalance = 5000000, // Tặng luôn 5 triệu làm vốn
                    Tier = "Gold"
                };
                _context.Users.Add(member);
                await _context.SaveChangesAsync();
            }

            // Trả về thông tin cho Mobile
            return Ok(new
            {
                id = member.Id,
                fullName = member.FullName,
                balance = member.WalletBalance,
                tier = member.Tier
            });
        }

        // 2. API XEM VÍ & LỊCH SỬ (Get Wallet)
        [HttpGet("{id}/wallet")]
        public async Task<IActionResult> GetWallet(string id)
        {
            var member = await _context.Users.FindAsync(id);
            if (member == null) return NotFound();

            var history = await _context.WalletTransactions
                .Where(t => t.MemberId == id)
                .OrderByDescending(t => t.CreatedDate)
                .ToListAsync();

            return Ok(new
            {
                balance = member.WalletBalance,
                transactions = history
            });
        }

        // 3. API NẠP TIỀN (Deposit)
        [HttpPost("deposit")]
        public async Task<IActionResult> Deposit([FromBody] DepositRequest req)
        {
            var member = await _context.Users.FindAsync(req.MemberId);
            if (member == null) return NotFound();

            // Cộng tiền vào ví
            member.WalletBalance += req.Amount;

            // Lưu lịch sử giao dịch
            var trans = new WalletTransaction
            {
                MemberId = member.Id,
                Amount = req.Amount,
                Type = "Deposit",
                Description = "Nạp tiền vào ví",
                Status = "Completed"
            };

            _context.WalletTransactions.Add(trans);
            await _context.SaveChangesAsync();

            return Ok(new { newBalance = member.WalletBalance });
        }
    }

    // Class phụ để nhận dữ liệu gửi lên
    public class LoginRequest { public string Username { get; set; } public string Password { get; set; } }
    public class DepositRequest { public string MemberId { get; set; } public decimal Amount { get; set; } }
}