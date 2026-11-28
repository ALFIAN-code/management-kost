import { Body, Controller, Get, Headers, Patch } from '@nestjs/common';
import {
  ApiBearerAuth,
  ApiHeader,
  ApiOperation,
  ApiTags,
} from '@nestjs/swagger';
import { CurrentUser } from '../../common/decorators/current-user.decorator';
import type { AuthenticatedUser } from '../../gateway/ports/query-gateway.port';
import { AuthService } from './auth.service';
import { UpdateProfileDto } from './dto/update-profile.dto';

@ApiTags('Auth')
@ApiBearerAuth()
@Controller('auth')
export class AuthController {
  constructor(private readonly authService: AuthService) {}

  @Get('me')
  @ApiOperation({
    summary: 'Ambil profil pengguna aktif beserta peran, biodata, dan izin',
  })
  @ApiHeader({ name: 'X-Building-ID', required: false })
  getMe(
    @CurrentUser() user: AuthenticatedUser,
    @Headers('x-building-id') buildingId?: string,
  ) {
    return this.authService.getMeDetails(user, buildingId);
  }

  @Patch('profile')
  @ApiOperation({ summary: 'Perbarui profil biodata pengguna aktif' })
  updateProfile(
    @CurrentUser() user: AuthenticatedUser,
    @Body() dto: UpdateProfileDto,
  ) {
    return this.authService.updateProfile(user.id, dto);
  }
}
