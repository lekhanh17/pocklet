using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Pocklet.Api.Common;
using Pocklet.Api.Data;
using Pocklet.Api.Dtos;

namespace Pocklet.Api.Controllers;

/// <summary>Khoản thu: lương, thưởng, được cho... Dùng cho màn Thống kê (thu, chi, còn lại).</summary>
[Route("api/incomes")]
public class IncomesController(AppDbContext db, TimeProvider clock) : ApiControllerBase
{
    /// <summary>
    /// Danh sách khoản thu. from, to là ngày yyyy-MM-dd theo giờ Việt Nam, tính cả hai đầu.
    /// Mới nhất trước, kèm tổng tiền. Không phân trang vì mỗi tháng thường chỉ vài khoản thu.
    /// </summary>
    [HttpGet]
    public async Task<ActionResult<IncomeListDto>> List(
        [FromQuery] DateOnly? from,
        [FromQuery] DateOnly? to,
        CancellationToken ct = default)
    {
        if (from != null && to != null && from > to) return FieldError("to", "Ngày kết thúc phải sau ngày bắt đầu");

        var userId = UserId;
        var query = db.Incomes.AsNoTracking().Where(i => i.UserId == userId);
        if (from != null)
        {
            var fromUtc = VnTime.StartOfDayUtc(from.Value);
            query = query.Where(i => i.ReceivedAt >= fromUtc);
        }
        if (to != null)
        {
            var toUtc = VnTime.StartOfDayUtc(to.Value.AddDays(1));
            query = query.Where(i => i.ReceivedAt < toUtc);
        }

        var items = await query
            .OrderByDescending(i => i.ReceivedAt).ThenByDescending(i => i.Id)
            .Take(1000)
            .ToListAsync(ct);

        return new IncomeListDto(items.Select(ToIncomeDto).ToList(), ToLong(items.Sum(i => i.Amount)));
    }

    [HttpGet("{id:int}")]
    public async Task<ActionResult<IncomeDto>> Get(int id, CancellationToken ct)
    {
        var income = await FindOwnedAsync(id, tracking: false, ct);
        if (income == null) return NotFoundProblem("Không tìm thấy khoản thu");
        return ToIncomeDto(income);
    }

    [HttpPost]
    [ProducesResponseType<IncomeDto>(StatusCodes.Status201Created)]
    public async Task<ActionResult<IncomeDto>> Create(IncomeRequest req, CancellationToken ct)
    {
        var invalid = Validate(req);
        if (invalid != null) return invalid;

        var now = clock.GetUtcNow().UtcDateTime;
        var income = new Income
        {
            UserId = UserId,
            Amount = req.Amount,
            ReceivedAt = req.ReceivedAt!.Value.UtcDateTime,
            Source = req.Source.Trim(),
            Note = NormalizeNote(req.Note),
            CreatedAt = now,
            UpdatedAt = now,
        };
        db.Incomes.Add(income);
        await db.SaveChangesAsync(ct);
        return StatusCode(StatusCodes.Status201Created, ToIncomeDto(income));
    }

    [HttpPut("{id:int}")]
    public async Task<ActionResult<IncomeDto>> Update(int id, IncomeRequest req, CancellationToken ct)
    {
        var income = await FindOwnedAsync(id, tracking: true, ct);
        if (income == null) return NotFoundProblem("Không tìm thấy khoản thu");

        var invalid = Validate(req);
        if (invalid != null) return invalid;

        income.Amount = req.Amount;
        income.ReceivedAt = req.ReceivedAt!.Value.UtcDateTime;
        income.Source = req.Source.Trim();
        income.Note = NormalizeNote(req.Note);
        income.UpdatedAt = clock.GetUtcNow().UtcDateTime;
        await db.SaveChangesAsync(ct);
        return ToIncomeDto(income);
    }

    [HttpDelete("{id:int}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    public async Task<ActionResult> Delete(int id, CancellationToken ct)
    {
        var income = await FindOwnedAsync(id, tracking: true, ct);
        if (income == null) return NotFoundProblem("Không tìm thấy khoản thu");

        db.Incomes.Remove(income);
        await db.SaveChangesAsync(ct);
        return NoContent();
    }

    private async Task<Income?> FindOwnedAsync(int id, bool tracking, CancellationToken ct)
    {
        var userId = UserId;
        var query = db.Incomes.Where(i => i.Id == id && i.UserId == userId);
        if (!tracking) query = query.AsNoTracking();
        return await query.FirstOrDefaultAsync(ct);
    }

    /// <summary>Nguồn thu không được rỗng; không cho chọn thời điểm sau hiện tại (giống BR-02 của khoản chi).</summary>
    private ActionResult? Validate(IncomeRequest req)
    {
        if (string.IsNullOrWhiteSpace(req.Source)) return FieldError("source", "Chọn nguồn thu");

        // Cho lệch 2 phút để đồng hồ điện thoại và server không khớp hẳn vẫn lưu được.
        if (req.ReceivedAt!.Value > clock.GetUtcNow().AddMinutes(2))
            return FieldError("receivedAt", "Không chọn được thời điểm sau hiện tại");

        return null;
    }

    private static string? NormalizeNote(string? note)
    {
        var trimmed = note?.Trim();
        return string.IsNullOrEmpty(trimmed) ? null : trimmed;
    }

    private static IncomeDto ToIncomeDto(Income i) => new(
        i.Id,
        ToLong(i.Amount),
        VnTime.FromUtc(i.ReceivedAt),
        i.Source,
        i.Note,
        VnTime.FromUtc(i.CreatedAt));
}