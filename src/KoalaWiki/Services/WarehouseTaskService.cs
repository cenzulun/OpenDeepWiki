using FastService;
using KoalaWiki.Domains.Warehouse;
using KoalaWiki.Dto;
using Microsoft.EntityFrameworkCore;

namespace KoalaWiki.Services;

/// <summary>
/// 仓库任务状态管理服务
/// </summary>
public class WarehouseTaskService(
    IKoalaWikiContext koala,
    ILogger<WarehouseTaskService> logger)
{
    /// <summary>
    /// 开始处理仓库任务
    /// </summary>
    /// <param name="warehouseId">仓库ID</param>
    /// <returns>操作结果</returns>
    public async Task<ResultDto<object>> StartTaskAsync(string warehouseId)
    {
        try
        {
            var warehouse = await koala.Warehouses
                .FirstOrDefaultAsync(x => x.Id == warehouseId);

            if (warehouse == null)
            {
                return ResultDto<object>.Error("仓库不存在");
            }

            // 检查仓库状态
            if (warehouse.Status == WarehouseStatus.Processing)
            {
                return ResultDto<object>.Error("仓库正在处理中，请勿重复开始");
            }

            if (warehouse.Status == WarehouseStatus.Completed)
            {
                return ResultDto<object>.Error("仓库已完成处理，无需重新开始");
            }

            // 更新仓库状态为处理中
            warehouse.Status = WarehouseStatus.Processing;
            warehouse.UpdatedAt = DateTime.UtcNow;

            await koala.SaveChangesAsync();

            logger.LogInformation("仓库任务已开始处理，仓库ID: {WarehouseId}", warehouseId);

            return ResultDto<object>.Success(new { message = "任务已开始处理" });
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "开始仓库任务失败，仓库ID: {WarehouseId}", warehouseId);
            return ResultDto<object>.Error($"开始任务失败: {ex.Message}");
        }
    }

    /// <summary>
    /// 暂停仓库任务
    /// </summary>
    /// <param name="warehouseId">仓库ID</param>
    /// <returns>操作结果</returns>
    public async Task<ResultDto<object>> PauseTaskAsync(string warehouseId)
    {
        try
        {
            var warehouse = await koala.Warehouses
                .FirstOrDefaultAsync(x => x.Id == warehouseId);

            if (warehouse == null)
            {
                return ResultDto<object>.Error("仓库不存在");
            }

            // 只有处理中的任务可以暂停
            if (warehouse.Status != WarehouseStatus.Processing)
            {
                return ResultDto<object>.Error("只有处理中的任务可以暂停");
            }

            // 更新仓库状态为待处理（暂停状态）
            warehouse.Status = WarehouseStatus.Pending;
            warehouse.UpdatedAt = DateTime.UtcNow;

            await koala.SaveChangesAsync();

            logger.LogInformation("仓库任务已暂停，仓库ID: {WarehouseId}", warehouseId);

            return ResultDto<object>.Success(new { message = "任务已暂停" });
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "暂停仓库任务失败，仓库ID: {WarehouseId}", warehouseId);
            return ResultDto<object>.Error($"暂停任务失败: {ex.Message}");
        }
    }

    /// <summary>
    /// 继续仓库任务
    /// </summary>
    /// <param name="warehouseId">仓库ID</param>
    /// <returns>操作结果</returns>
    public async Task<ResultDto<object>> ResumeTaskAsync(string warehouseId)
    {
        try
        {
            var warehouse = await koala.Warehouses
                .FirstOrDefaultAsync(x => x.Id == warehouseId);

            if (warehouse == null)
            {
                return ResultDto<object>.Error("仓库不存在");
            }

            // 只有待处理的任务可以继续
            if (warehouse.Status != WarehouseStatus.Pending)
            {
                return ResultDto<object>.Error("只有待处理的任务可以继续");
            }

            // 更新仓库状态为处理中
            warehouse.Status = WarehouseStatus.Processing;
            warehouse.UpdatedAt = DateTime.UtcNow;

            await koala.SaveChangesAsync();

            logger.LogInformation("仓库任务已继续，仓库ID: {WarehouseId}", warehouseId);

            return ResultDto<object>.Success(new { message = "任务已继续" });
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "继续仓库任务失败，仓库ID: {WarehouseId}", warehouseId);
            return ResultDto<object>.Error($"继续任务失败: {ex.Message}");
        }
    }

    /// <summary>
    /// 获取仓库任务状态
    /// </summary>
    /// <param name="warehouseId">仓库ID</param>
    /// <returns>任务状态信息</returns>
    public async Task<ResultDto<object>> GetTaskStatusAsync(string warehouseId)
    {
        try
        {
            var warehouse = await koala.Warehouses
                .AsNoTracking()
                .FirstOrDefaultAsync(x => x.Id == warehouseId);

            if (warehouse == null)
            {
                return ResultDto<object>.Error("仓库不存在");
            }

            var statusInfo = new
            {
                warehouse.Id,
                warehouse.Name,
                warehouse.OrganizationName,
                Status = warehouse.Status.ToString(),
                StatusCode = (int)warehouse.Status,
                warehouse.CreatedAt,
                warehouse.UpdatedAt,
                Progress = GetProgressDescription(warehouse.Status),
                CanStart = warehouse.Status != WarehouseStatus.Processing && warehouse.Status != WarehouseStatus.Completed,
                CanPause = warehouse.Status == WarehouseStatus.Processing,
                CanResume = warehouse.Status == WarehouseStatus.Pending
            };

            return ResultDto<object>.Success(statusInfo);
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "获取仓库任务状态失败，仓库ID: {WarehouseId}", warehouseId);
            return ResultDto<object>.Error($"获取任务状态失败: {ex.Message}");
        }
    }

    /// <summary>
    /// 获取所有仓库的任务状态列表
    /// </summary>
    /// <returns>任务状态列表</returns>
    public async Task<ResultDto<object>> GetAllTaskStatusAsync()
    {
        try
        {
            var warehouses = await koala.Warehouses
                .AsNoTracking()
                .Where(x => x.Status == WarehouseStatus.Pending || x.Status == WarehouseStatus.Processing)
                .OrderByDescending(x => x.UpdatedAt)
                .Select(x => new
                {
                    x.Id,
                    x.Name,
                    x.OrganizationName,
                    Status = x.Status.ToString(),
                    StatusCode = (int)x.Status,
                    x.CreatedAt,
                    x.UpdatedAt,
                    Progress = GetProgressDescription(x.Status),
                    CanStart = x.Status != WarehouseStatus.Processing && x.Status != WarehouseStatus.Completed,
                    CanPause = x.Status == WarehouseStatus.Processing,
                    CanResume = x.Status == WarehouseStatus.Pending
                })
                .ToListAsync();

            return ResultDto<object>.Success(warehouses);
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "获取所有仓库任务状态失败");
            return ResultDto<object>.Error($"获取任务状态列表失败: {ex.Message}");
        }
    }

    /// <summary>
    /// 获取进度描述
    /// </summary>
    /// <param name="status">仓库状态</param>
    /// <returns>进度描述</returns>
    private static string GetProgressDescription(WarehouseStatus status)
    {
        return status switch
        {
            WarehouseStatus.Pending => "待处理",
            WarehouseStatus.Processing => "处理中",
            WarehouseStatus.Completed => "已完成",
            WarehouseStatus.Canceled => "已取消",
            WarehouseStatus.Unauthorized => "未授权",
            WarehouseStatus.Failed => "已失败",
            _ => status.ToString()
        };
    }
}